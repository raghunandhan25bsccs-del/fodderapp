import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../marketplace/domain/models/fodder_product.dart';
import '../../../marketplace/domain/state/marketplace_catalog.dart';
import '../../../marketplace/presentation/pages/fodder_detail_page.dart';
import '../../../marketplace/presentation/pages/price_comparison_page.dart';
import '../../domain/models/shortage_alert.dart';
import 'price_alerts_page.dart';

/// Screen displaying fodder shortage alerts based on product availability
/// and user-selected locations.
class ShortageAlertsPage extends StatefulWidget {
  const ShortageAlertsPage({super.key});

  @override
  State<ShortageAlertsPage> createState() => _ShortageAlertsPageState();
}

class _ShortageAlertsPageState extends State<ShortageAlertsPage> {
  final Set<String> _selectedLocations = {
    FodderLocations.pollachi,
    FodderLocations.udumalpet,
    FodderLocations.sulur,
    FodderLocations.annur,
  };

  static const List<String> _locations = [
    FodderLocations.pollachi,
    FodderLocations.udumalpet,
    FodderLocations.sulur,
    FodderLocations.annur,
  ];

  void _toggleLocation(String location, bool selected) {
    setState(() {
      if (selected) {
        _selectedLocations.add(location);
      } else if (_selectedLocations.length > 1) {
        _selectedLocations.remove(location);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fodder Shortage Alerts'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PriceAlertsPage(),
                ),
              );
            },
            icon: const Icon(Icons.trending_up_rounded, size: 18),
            label: const Text('Price Alerts'),
          ),
        ],
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<FodderProduct>>(
          valueListenable: MarketplaceCatalog.instance.products,
          builder: (context, products, _) {
            final alerts = ShortageAlertEvaluator.evaluate(
              products,
              selectedLocations: _selectedLocations,
            );

            return ListView(
              padding: const EdgeInsets.all(AppConstants.pagePadding),
              children: [
                const Text('Monitored Locations', style: AppTypography.titleLarge),
                const SizedBox(height: 4),
                const Text(
                  'Alerts trigger when stock drops to 500 kg or less, or when a listing becomes unavailable.',
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _locations.map((loc) {
                    final selected = _selectedLocations.contains(loc);
                    return FilterChip(
                      label: Text(loc),
                      selected: selected,
                      onSelected: (value) => _toggleLocation(loc, value),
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
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                Text(
                  'Active Alerts (${alerts.length})',
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: AppConstants.itemSpacing),
                if (alerts.isEmpty)
                  const AppCard(
                    backgroundColor: AppColors.primaryLight,
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'All monitored locations have healthy fodder stock.',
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
                      child: _AlertCard(alert: alert),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final ShortageAlert alert;

  @override
  Widget build(BuildContext context) {
    final isCritical = alert.severity == AlertSeverity.critical;
    final accentColor = isCritical ? AppColors.error : AppColors.warning;

    return AppCard(
      borderColor: accentColor.withValues(alpha: 0.4),
      onTap: () {
        if (alert.product != null) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => FodderDetailPage(product: alert.product!),
            ),
          );
        } else {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const PriceComparisonPage(),
            ),
          );
        }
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
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCritical
                          ? Icons.error_outline_rounded
                          : Icons.warning_amber_rounded,
                      size: 14,
                      color: accentColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${alert.severity.label} • ${alert.location}',
                      style: AppTypography.bodySmall.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(alert.title, style: AppTypography.titleMedium),
          const SizedBox(height: 4),
          Text(alert.message, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}
