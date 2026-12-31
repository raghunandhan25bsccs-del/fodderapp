import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../marketplace/domain/models/fodder_product.dart';
import '../../domain/models/delivery_booking.dart';
import '../../domain/state/orders_store.dart';
import 'booking_confirmation_page.dart';

/// Delivery booking screen with quantity selection, delivery address,
/// preferred delivery date picker, and booking confirmation.
class DeliveryBookingPage extends StatefulWidget {
  const DeliveryBookingPage({
    super.key,
    required this.product,
    this.initialQuantityKg = 50,
  });

  final FodderProduct product;
  final int initialQuantityKg;

  @override
  State<DeliveryBookingPage> createState() => _DeliveryBookingPageState();
}

class _DeliveryBookingPageState extends State<DeliveryBookingPage> {
  static const int _quantityStepKg = 50;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _addressController = TextEditingController();

  late int _quantityKg;
  late DateTime _preferredDate;

  @override
  void initState() {
    super.initState();
    _quantityKg = widget.initialQuantityKg.clamp(
      widget.product.availableKg < _quantityStepKg
          ? widget.product.availableKg
          : _quantityStepKg,
      widget.product.availableKg,
    );
    _preferredDate = DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  double get _totalPrice => widget.product.pricePerKg * _quantityKg;

  String get _formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${_preferredDate.day} ${months[_preferredDate.month - 1]} ${_preferredDate.year}';
  }

  void _decrementQuantity() {
    if (_quantityKg <= _quantityStepKg) return;
    setState(() => _quantityKg -= _quantityStepKg);
  }

  void _incrementQuantity() {
    if (_quantityKg + _quantityStepKg > widget.product.availableKg) return;
    setState(() => _quantityKg += _quantityStepKg);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _preferredDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked == null) return;
    setState(() => _preferredDate = picked);
  }

  void _confirmBooking() {
    if (!_formKey.currentState!.validate()) return;

    final booking = DeliveryBooking(
      bookingId: 'ORD-${1043 + OrdersStore.instance.bookings.value.length}',
      productTitle: widget.product.title,
      sellerName: widget.product.sellerName,
      quantityKg: _quantityKg,
      totalPrice: _totalPrice,
      deliveryAddress: _addressController.text.trim(),
      preferredDate: _preferredDate,
    );

    OrdersStore.instance.addBooking(booking);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => BookingConfirmationPage(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Delivery'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  backgroundColor: AppColors.primaryLight,
                  borderColor: AppColors.primary.withValues(alpha: 0.25),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.eco_rounded,
                        color: AppColors.primary,
                        size: 32,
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
                              '${product.sellerName} • ${product.formattedPrice}',
                              style: AppTypography.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                const Text('Quantity', style: AppTypography.titleLarge),
                const SizedBox(height: AppConstants.itemSpacing),
                AppCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$_quantityKg kg', style: AppTypography.titleLarge),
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
                          IconButton.outlined(
                            onPressed: _quantityKg > _quantityStepKg
                                ? _decrementQuantity
                                : null,
                            tooltip: 'Decrease booking quantity',
                            icon: const Icon(Icons.remove_rounded, size: 18),
                          ),
                          const SizedBox(width: 10),
                          IconButton.outlined(
                            onPressed: _quantityKg + _quantityStepKg <=
                                    product.availableKg
                                ? _incrementQuantity
                                : null,
                            tooltip: 'Increase booking quantity',
                            icon: const Icon(Icons.add_rounded, size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                const Text('Delivery Details', style: AppTypography.titleLarge),
                const SizedBox(height: AppConstants.itemSpacing),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _addressController,
                        label: 'Delivery Address',
                        hintText: 'Farm name, road, village, landmark...',
                        prefixIcon: Icons.location_on_outlined,
                        maxLines: 2,
                        textInputAction: TextInputAction.done,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Delivery address',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Preferred Delivery Date',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        onTap: _pickDate,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _formattedDate,
                                style: AppTypography.bodyLarge,
                              ),
                            ),
                            Text(
                              'Change',
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                AppButton(
                  label: 'Confirm Booking • ₹${_totalPrice.toStringAsFixed(2)}',
                  icon: Icons.local_shipping_outlined,
                  onPressed: _confirmBooking,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
