import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/models/delivery_booking.dart';

/// Color-coded status pill for [OrderStatus].
class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({
    super.key,
    required this.status,
  });

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      OrderStatus.pending => (
          AppColors.warning.withValues(alpha: 0.14),
          AppColors.warning,
        ),
      OrderStatus.accepted => (AppColors.primaryLight, AppColors.primaryDark),
      OrderStatus.delivered => (AppColors.primary, AppColors.textOnPrimary),
      OrderStatus.cancelled => (
          AppColors.error.withValues(alpha: 0.12),
          AppColors.error,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: AppTypography.bodySmall.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
