import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/models/fodder_product.dart';
import '../../domain/state/marketplace_catalog.dart';
import 'fodder_detail_page.dart';

/// Sort options for comparing nearby seller fodder prices and quantities.
enum ComparisonSort {
  lowestPrice('Lowest Price'),
  highestQuantity('Highest Stock'),
  highestRated('Top Rated');

  const ComparisonSort(this.label);

  final String label;
}

/// Screen displaying nearby sellers and allowing buyers to compare fodder
/// prices and available quantities side-by-side.
class PriceComparisonPage extends StatefulWidget {
  const PriceComparisonPage({super.key});

  @override
  State<PriceComparisonPage> createState() => _PriceComparisonPageState();
}

class _PriceComparisonPageState extends State<PriceComparisonPage> {
  String _selectedCategory = FodderCategories.all;
  ComparisonSort _sortBy = ComparisonSort.lowestPrice;
  final Set<String> _selectedIds = {};

  List<FodderProduct> _prepareProducts(List<FodderProduct> all) {
    final filtered = _selectedCategory == FodderCategories.all
        ? List<FodderProduct>.from(all)
        : all.where((p) => p.category == _selectedCategory).toList();

    filtered.sort((a, b) {
      return switch (_sortBy) {
        ComparisonSort.lowestPrice => a.pricePerKg.compareTo(b.pricePerKg),
        ComparisonSort.highestQuantity => b.availableKg.compareTo(a.availableKg),
        ComparisonSort.highestRated =>
          b.sellerRating.compareTo(a.sellerRating),
      };
    });
    return filtered;
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        if (_selectedIds.length >= 2) {
          _selectedIds.remove(_selectedIds.first);
        }
        _selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Prices & Sellers'),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<FodderProduct>>(
          valueListenable: MarketplaceCatalog.instance.products,
          builder: (context, allProducts, _) {
            final products = _prepareProducts(allProducts);
            final lowestPrice = products.isEmpty
                ? null
                : products
                    .map((p) => p.pricePerKg)
                    .reduce((a, b) => a < b ? a : b);
            final highestQty = products.isEmpty
                ? null
                : products
                    .map((p) => p.availableKg)
                    .reduce((a, b) => a > b ? a : b);
            final compared = products
                .where((p) => _selectedIds.contains(p.id))
                .toList();

            return ListView(
              padding: const EdgeInsets.all(AppConstants.pagePadding),
              children: [
                const Text(
                  'Nearby Sellers',
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Select up to 2 listings to compare prices and stock side-by-side.',
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: FodderCategories.values.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = FodderCategories.values[index];
                      final selected = cat == _selectedCategory;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: selected ? AppColors.primary : AppColors.border,
                        ),
                        labelStyle: AppTypography.bodySmall.copyWith(
                          color: selected
                              ? AppColors.textOnPrimary
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        showCheckmark: false,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: ComparisonSort.values.map((sort) {
                    final selected = sort == _sortBy;
                    return ChoiceChip(
                      label: Text(sort.label),
                      selected: selected,
                      onSelected: (_) => setState(() => _sortBy = sort),
                      selectedColor: AppColors.primaryLight,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: AppTypography.bodySmall.copyWith(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      showCheckmark: false,
                    );
                  }).toList(),
                ),
                if (compared.length == 2) ...[
                  const SizedBox(height: AppConstants.sectionSpacing),
                  _SideBySideComparisonCard(
                    first: compared[0],
                    second: compared[1],
                    onClear: () => setState(() => _selectedIds.clear()),
                  ),
                ],
                const SizedBox(height: AppConstants.sectionSpacing),
                ...products.map((product) {
                  final isBestPrice =
                      lowestPrice != null && product.pricePerKg == lowestPrice;
                  final isLargestStock =
                      highestQty != null && product.availableKg == highestQty;
                  final isSelected = _selectedIds.contains(product.id);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      borderColor:
                          isSelected ? AppColors.primary : AppColors.border,
                      onTap: () => _toggleSelection(product.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  product.title,
                                  style: AppTypography.titleMedium,
                                ),
                              ),
                              Text(
                                product.formattedPrice,
                                style: AppTypography.titleMedium.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${product.sellerName} • ${product.sellerLocation} • ★ ${product.sellerRating.toStringAsFixed(1)}',
                            style: AppTypography.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _HighlightBadge(
                                label: '${product.availableKg} kg stock',
                                isPrimary: false,
                              ),
                              if (isBestPrice)
                                const _HighlightBadge(
                                  label: 'Best Price',
                                  isPrimary: true,
                                ),
                              if (isLargestStock)
                                const _HighlightBadge(
                                  label: 'Largest Stock',
                                  isPrimary: true,
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isSelected
                                    ? 'Selected for comparison'
                                    : 'Tap card to compare',
                                style: AppTypography.bodySmall.copyWith(
                                  color: isSelected
                                      ? AppColors.primaryDark
                                      : AppColors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          FodderDetailPage(product: product),
                                    ),
                                  );
                                },
                                child: const Text('View Details'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HighlightBadge extends StatelessWidget {
  const _HighlightBadge({
    required this.label,
    required this.isPrimary,
  });

  final String label;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPrimary ? AppColors.primaryLight : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall.copyWith(
          color: isPrimary ? AppColors.primaryDark : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SideBySideComparisonCard extends StatelessWidget {
  const _SideBySideComparisonCard({
    required this.first,
    required this.second,
    required this.onClear,
  });

  final FodderProduct first;
  final FodderProduct second;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.primaryLight,
      borderColor: AppColors.primary.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Side-by-Side Comparison',
                style: AppTypography.titleMedium,
              ),
              TextButton(
                onPressed: onClear,
                child: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _CompareRow(
            metric: 'Product',
            left: first.title,
            right: second.title,
          ),
          const Divider(height: 16),
          _CompareRow(
            metric: 'Price',
            left: first.formattedPrice,
            right: second.formattedPrice,
          ),
          const Divider(height: 16),
          _CompareRow(
            metric: 'Quantity',
            left: '${first.availableKg} kg',
            right: '${second.availableKg} kg',
          ),
          const Divider(height: 16),
          _CompareRow(
            metric: 'Seller',
            left: first.sellerName,
            right: second.sellerName,
          ),
        ],
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow({
    required this.metric,
    required this.left,
    required this.right,
  });

  final String metric;
  final String left;
  final String right;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(metric, style: AppTypography.bodySmall),
        ),
        Expanded(
          child: Text(
            left,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            right,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
