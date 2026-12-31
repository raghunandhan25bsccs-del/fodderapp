import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/models/delivery_booking.dart';

/// Confirmation screen shown after a delivery booking is submitted.
class BookingConfirmationPage extends StatelessWidget {
  const BookingConfirmationPage({
    super.key,
    required this.booking,
  });

  final DeliveryBooking booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmation'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 44,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Delivery Booking Confirmed!',
                textAlign: TextAlign.center,
                style: AppTypography.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Booking ID: ${booking.bookingId}',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              AppCard(
                child: Column(
                  children: [
                    _SummaryRow(
                      label: 'Product',
                      value: booking.productTitle,
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: 'Seller',
                      value: booking.sellerName,
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: 'Quantity',
                      value: '${booking.quantityKg} kg',
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: 'Preferred Date',
                      value: booking.formattedDate,
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: 'Delivery Address',
                      value: booking.deliveryAddress,
                    ),
                    const Divider(height: 20),
                    _SummaryRow(
                      label: 'Total Amount',
                      value: booking.formattedTotal,
                      highlight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              AppButton(
                label: 'Done',
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMedium),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: highlight
                ? AppTypography.titleMedium.copyWith(color: AppColors.primary)
                : AppTypography.bodyLarge,
          ),
        ),
      ],
    );
  }
}
