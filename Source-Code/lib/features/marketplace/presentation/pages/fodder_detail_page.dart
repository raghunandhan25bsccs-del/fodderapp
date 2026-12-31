import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../orders/presentation/pages/delivery_booking_page.dart';
import '../../domain/models/fodder_product.dart';

/// Product details page with swipeable image gallery, description,
/// unit & total price, quantity selector, and seller information.
class FodderDetailPage extends StatefulWidget {
  const FodderDetailPage({
    super.key,
    required this.product,
  });

  final FodderProduct product;

  @override
  State<FodderDetailPage> createState() => _FodderDetailPageState();
}

class _FodderDetailPageState extends State<FodderDetailPage> {
  static const int _quantityStepKg = 50;
  int _currentImageIndex = 0;
  int _quantityKg = 50;

  @override
  void initState() {
    super.initState();
    _quantityKg = widget.product.availableKg < _quantityStepKg
        ? widget.product.availableKg
        : _quantityStepKg;
  }

  void _decrementQuantity() {
    if (_quantityKg <= _quantityStepKg) return;
    setState(() => _quantityKg -= _quantityStepKg);
  }

  void _incrementQuantity() {
    if (_quantityKg + _quantityStepKg > widget.product.availableKg) return;
    setState(() => _quantityKg += _quantityStepKg);
  }

  double get _totalPrice => widget.product.pricePerKg * _quantityKg;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.images;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.title),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProductGallery(
                images: images,
                category: product.category,
                currentIndex: _currentImageIndex,
                onPageChanged: (index) {
                  setState(() => _currentImageIndex = index);
                },
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      product.title,
                      style: AppTypography.headlineMedium,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    product.formattedPrice,
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: product.isAvailable
                      ? AppColors.primaryLight
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  product.isAvailable
                      ? '${product.availableKg} kg in stock'
                      : 'Currently unavailable',
                  style: AppTypography.bodySmall.copyWith(
                    color: product.isAvailable
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Description', style: AppTypography.titleLarge),
              const SizedBox(height: 6),
              Text(product.description, style: AppTypography.bodyLarge),
              const SizedBox(height: AppConstants.sectionSpacing),
              const Text('Order Quantity', style: AppTypography.titleLarge),
              const SizedBox(height: AppConstants.itemSpacing),
              AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_quantityKg kg',
                          style: AppTypography.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Total: ₹${_totalPrice.toStringAsFixed(2)}',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _QuantityButton(
                          icon: Icons.remove_rounded,
                          tooltip: 'Decrease quantity',
                          onPressed: _quantityKg > _quantityStepKg
                              ? _decrementQuantity
                              : null,
                        ),
                        const SizedBox(width: 10),
                        _QuantityButton(
                          icon: Icons.add_rounded,
                          tooltip: 'Increase quantity',
                          onPressed:
                              _quantityKg + _quantityStepKg <=
                                      product.availableKg
                                  ? _incrementQuantity
                                  : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              const Text('Seller Information', style: AppTypography.titleLarge),
              const SizedBox(height: AppConstants.itemSpacing),
              AppCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppColors.primaryLight,
                          child: Icon(
                            Icons.storefront_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    product.sellerName,
                                    style: AppTypography.titleMedium,
                                  ),
                                  if (product.isVerifiedSeller) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                product.sellerLocation,
                                style: AppTypography.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '★ ${product.sellerRating.toStringAsFixed(1)}',
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          product.sellerPhone,
                          style: AppTypography.bodyLarge,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              AppButton(
                label: product.isAvailable
                    ? 'Book Delivery • ₹${_totalPrice.toStringAsFixed(2)}'
                    : 'Currently Unavailable',
                icon: Icons.local_shipping_outlined,
                onPressed: product.isAvailable
                    ? () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DeliveryBookingPage(
                              product: product,
                              initialQuantityKg: _quantityKg,
                            ),
                          ),
                        );
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductGallery extends StatelessWidget {
  const _ProductGallery({
    required this.images,
    required this.category,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<String> images;
  final String category;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              child: SizedBox(
                height: 220,
                width: double.infinity,
                child: PageView.builder(
                  itemCount: images.length,
                  onPageChanged: onPageChanged,
                  itemBuilder: (_, index) {
                    return Image.network(
                      images[index],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.primaryLight,
                        child: const Center(
                          child: Icon(
                            Icons.grass_rounded,
                            size: 64,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  category,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(images.length, (index) {
              final isActive = index == currentIndex;
              return Container(
                width: isActive ? 18 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 18),
      style: IconButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
      ),
    );
  }
}
