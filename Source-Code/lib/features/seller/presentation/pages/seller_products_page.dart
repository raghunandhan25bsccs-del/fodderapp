import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../marketplace/domain/models/fodder_product.dart';
import '../../../marketplace/domain/state/marketplace_catalog.dart';
import '../../../marketplace/presentation/pages/fodder_detail_page.dart';
import 'add_product_page.dart';

/// Seller product management screen for viewing, editing, toggling availability,
/// and deleting fodder listings.
class SellerProductsPage extends StatelessWidget {
  const SellerProductsPage({super.key});

  Future<void> _openAddProduct(BuildContext context) async {
    final created = await Navigator.of(context).push<FodderProduct>(
      MaterialPageRoute<FodderProduct>(
        builder: (_) => const AddProductPage(),
      ),
    );
    if (!context.mounted || created == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Published "${created.title}" to Marketplace')),
    );
  }

  Future<void> _openEditProduct(
    BuildContext context,
    FodderProduct product,
  ) async {
    final updated = await Navigator.of(context).push<FodderProduct>(
      MaterialPageRoute<FodderProduct>(
        builder: (_) => AddProductPage(existingProduct: product),
      ),
    );
    if (!context.mounted || updated == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Updated "${updated.title}"')),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    FodderProduct product,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Listing?'),
        content: Text(
          'Remove "${product.title}" from the marketplace?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;
    MarketplaceCatalog.instance.removeProduct(product.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${product.title}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
        actions: [
          IconButton(
            onPressed: () => _openAddProduct(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add Product',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddProduct(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Product'),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<FodderProduct>>(
          valueListenable: MarketplaceCatalog.instance.products,
          builder: (context, products, _) {
            if (products.isEmpty) {
              return const Center(
                child: Text(
                  'No products listed yet.',
                  style: AppTypography.bodyMedium,
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.pagePadding,
                AppConstants.pagePadding,
                AppConstants.pagePadding,
                96,
              ),
              itemCount: products.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppConstants.itemSpacing),
              itemBuilder: (context, index) {
                final product = products[index];
                return AppCard(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FodderDetailPage(product: product),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.eco_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.title,
                                  style: AppTypography.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${product.formattedPrice} • ${product.availableKg} kg',
                                  style: AppTypography.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: product.isAvailable
                                  ? AppColors.primaryLight
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              product.isAvailable ? 'Available' : 'Unavailable',
                              style: AppTypography.bodySmall.copyWith(
                                color: product.isAvailable
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Available',
                                style: AppTypography.bodyMedium,
                              ),
                              const SizedBox(width: 6),
                              Switch(
                                value: product.isAvailable,
                                activeThumbColor: AppColors.primary,
                                onChanged: (_) {
                                  MarketplaceCatalog.instance
                                      .toggleAvailability(product.id);
                                },
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () =>
                                    _openEditProduct(context, product),
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: AppColors.primary,
                                ),
                                tooltip: 'Edit product',
                              ),
                              IconButton(
                                onPressed: () =>
                                    _confirmDelete(context, product),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.error,
                                ),
                                tooltip: 'Delete listing',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
