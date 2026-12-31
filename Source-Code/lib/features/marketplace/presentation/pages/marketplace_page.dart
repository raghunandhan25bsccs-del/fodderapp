import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../seller/presentation/pages/add_product_page.dart';
import '../../domain/models/fodder_product.dart';
import '../../domain/state/marketplace_catalog.dart';
import '../widgets/fodder_product_card.dart';
import '../widgets/marketplace_filter_sheet.dart';
import 'fodder_detail_page.dart';
import 'price_comparison_page.dart';

/// Marketplace screen displaying fodder product cards with search,
/// location, price, and category filters.
class MarketplacePage extends StatefulWidget {
  const MarketplacePage({super.key});

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  final TextEditingController _searchController = TextEditingController();
  MarketplaceFilterOptions _filters = const MarketplaceFilterOptions();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FodderProduct> _filterProducts(List<FodderProduct> allProducts) {
    final query = _searchQuery.trim().toLowerCase();
    return allProducts.where((product) {
      final matchesCategory = _filters.category == FodderCategories.all ||
          product.category == _filters.category;
      final matchesLocation = _filters.location == FodderLocations.all ||
          product.city == _filters.location;
      final matchesPrice = product.pricePerKg <= _filters.maxPrice;
      final matchesQuery = query.isEmpty ||
          product.title.toLowerCase().contains(query) ||
          product.sellerName.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.city.toLowerCase().contains(query);
      return matchesCategory && matchesLocation && matchesPrice && matchesQuery;
    }).toList();
  }

  Future<void> _openAddProduct() async {
    final created = await Navigator.of(context).push<FodderProduct>(
      MaterialPageRoute<FodderProduct>(
        builder: (_) => const AddProductPage(),
      ),
    );
    if (!mounted || created == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${created.title}" to Marketplace')),
    );
  }

  Future<void> _openFilterSheet() async {
    final updated = await showModalBottomSheet<MarketplaceFilterOptions>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => MarketplaceFilterSheet(initialFilters: _filters),
    );
    if (!mounted || updated == null) return;
    setState(() => _filters = updated);
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _filters = const MarketplaceFilterOptions();
    });
  }

  void _openProductDetail(FodderProduct product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FodderDetailPage(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PriceComparisonPage(),
                ),
              );
            },
            tooltip: 'Compare Prices',
            icon: const Icon(Icons.compare_arrows_rounded),
          ),
          IconButton(
            onPressed: _openAddProduct,
            tooltip: 'Add Product',
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          IconButton(
            onPressed: _openFilterSheet,
            tooltip: 'Filters',
            icon: Badge(
              isLabelVisible: _filters.hasActiveFilters,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<FodderProduct>>(
          valueListenable: MarketplaceCatalog.instance.products,
          builder: (context, allProducts, _) {
            final products = _filterProducts(allProducts);
            return ListView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          children: [
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _searchController,
                    hintText: 'Search fodder, seller, or location...',
                    prefixIcon: Icons.search_rounded,
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _openFilterSheet,
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: const Text('Filters'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: FodderCategories.values.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = FodderCategories.values[index];
                  final isSelected = category == _filters.category;
                  return ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(
                        () => _filters = _filters.copyWith(category: category),
                      );
                    },
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                    labelStyle: AppTypography.bodyMedium.copyWith(
                      color: isSelected
                          ? AppColors.textOnPrimary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    showCheckmark: false,
                  );
                },
              ),
            ),
            if (_filters.hasActiveFilters || _searchQuery.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (_filters.location != FodderLocations.all)
                          _ActiveFilterTag(label: _filters.location),
                        if (_filters.maxPrice <
                            MarketplaceFilterOptions.defaultMaxPrice)
                          _ActiveFilterTag(
                            label: '≤ ₹${_filters.maxPrice.toStringAsFixed(0)}/kg',
                          ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _clearAllFilters,
                    child: const Text('Clear all'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppConstants.sectionSpacing),
            Text(
              'Available Fodder (${products.length})',
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            if (products.isEmpty)
              AppCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      const Text(
                        'No fodder products match your search or filters.',
                        style: AppTypography.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      AppButton(
                        label: 'Reset Filters',
                        variant: AppButtonVariant.text,
                        isFullWidth: false,
                        onPressed: _clearAllFilters,
                      ),
                    ],
                  ),
                ),
              )
            else
              ...products.map(
                (product) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FodderProductCard(
                    product: product,
                    onTap: () => _openProductDetail(product),
                  ),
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

class _ActiveFilterTag extends StatelessWidget {
  const _ActiveFilterTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
