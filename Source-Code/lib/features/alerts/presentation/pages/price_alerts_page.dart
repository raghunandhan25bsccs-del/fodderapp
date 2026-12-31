import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../marketplace/domain/models/fodder_product.dart';
import '../../../marketplace/presentation/pages/fodder_detail_page.dart';
import '../../domain/models/price_alert.dart';

/// Screen for configuring monitored fodder categories and viewing
/// notifications when fodder prices increase.
class PriceAlertsPage extends StatelessWidget {
  const PriceAlertsPage({super.key});

  static const List<String> _categories = [
    FodderCategories.greenFodder,
    FodderCategories.hay,
    FodderCategories.silage,
    FodderCategories.animalFeed,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Price Monitoring & Alerts'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          children: [
            const Text('Monitored Categories', style: AppTypography.titleLarge),
            const SizedBox(height: 4),
            const Text(
              'Receive notifications whenever a seller increases prices in selected categories.',
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<Set<String>>(
              valueListenable: PriceMonitorStore.instance.monitoredCategories,
              builder: (context, selectedCategories, _) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((cat) {
                    final selected = selectedCategories.contains(cat);
                    return FilterChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) =>
                          PriceMonitorStore.instance.toggleCategory(cat),
                      selectedColor: AppColors.primaryLight,
                      checkmarkColor: AppColors.primaryDark,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: AppTypography.bodySmall.copyWith(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: AppConstants.sectionSpacing),
            ValueListenableBuilder<List<PriceAlert>>(
              valueListenable: PriceMonitorStore.instance.alerts,
              builder: (context, alerts, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price Increase Alerts (${alerts.length})',
                      style: AppTypography.titleLarge,
                    ),
                    const SizedBox(height: AppConstants.itemSpacing),
                    if (alerts.isEmpty)
                      const AppCard(
                        backgroundColor: AppColors.primaryLight,
                        child: Row(
                          children: [
                            Icon(
                              Icons.trending_flat_rounded,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'No price increases detected across monitored categories.',
                                style: AppTypography.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...alerts.map(
                        (alert) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppConstants.itemSpacing,
                          ),
                          child: _PriceAlertCard(alert: alert),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceAlertCard extends StatelessWidget {
  const _PriceAlertCard({required this.alert});

  final PriceAlert alert;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: AppColors.warning.withValues(alpha: 0.45),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => FodderDetailPage(product: alert.product),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 14,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${alert.increasePercentage.toStringAsFixed(1)}% • ${alert.product.category}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () =>
                    PriceMonitorStore.instance.dismissAlert(alert.id),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                tooltip: 'Dismiss alert',
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(alert.product.title, style: AppTypography.titleMedium),
          const SizedBox(height: 4),
          Text(
            '${alert.product.sellerName} • ₹${alert.previousPrice.toStringAsFixed(2)} → ₹${alert.currentPrice.toStringAsFixed(2)} / kg',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
