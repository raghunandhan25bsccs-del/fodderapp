import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/models/delivery_booking.dart';
import '../../domain/state/orders_store.dart';
import '../widgets/order_status_badge.dart';

/// Orders screen providing Buyer and Seller views with Pending, Accepted,
/// Delivered, and Cancelled order statuses.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  OrderStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Orders'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Buyer Orders'),
              Tab(text: 'Seller Orders'),
            ],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.pagePadding,
                  12,
                  AppConstants.pagePadding,
                  4,
                ),
                child: SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _StatusFilterChip(
                        label: 'All',
                        selected: _selectedStatus == null,
                        onSelected: () =>
                            setState(() => _selectedStatus = null),
                      ),
                      const SizedBox(width: 8),
                      ...OrderStatus.values.map(
                        (status) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _StatusFilterChip(
                            label: status.label,
                            selected: _selectedStatus == status,
                            onSelected: () =>
                                setState(() => _selectedStatus = status),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ValueListenableBuilder<List<DeliveryBooking>>(
                  valueListenable: OrdersStore.instance.bookings,
                  builder: (context, bookings, _) {
                    final filtered = _selectedStatus == null
                        ? bookings
                        : bookings
                            .where((b) => b.status == _selectedStatus)
                            .toList();

                    return TabBarView(
                      children: [
                        _OrdersListView(
                          bookings: filtered,
                          isSellerView: false,
                        ),
                        _OrdersListView(
                          bookings: filtered,
                          isSellerView: true,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      labelStyle: AppTypography.bodySmall.copyWith(
        color: selected ? AppColors.textOnPrimary : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      showCheckmark: false,
    );
  }
}

class _OrdersListView extends StatelessWidget {
  const _OrdersListView({
    required this.bookings,
    required this.isSellerView,
  });

  final List<DeliveryBooking> bookings;
  final bool isSellerView;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const Center(
        child: Text(
          'No orders match the selected status.',
          style: AppTypography.bodyMedium,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppConstants.pagePadding),
      itemCount: bookings.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: AppConstants.itemSpacing),
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _OrderCard(
          booking: booking,
          isSellerView: isSellerView,
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.booking,
    required this.isSellerView,
  });

  final DeliveryBooking booking;
  final bool isSellerView;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(booking.bookingId, style: AppTypography.titleMedium),
              OrderStatusBadge(status: booking.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${booking.productTitle} • ${booking.quantityKg} kg',
            style: AppTypography.bodyLarge,
          ),
          const SizedBox(height: 4),
          Text(
            '${booking.sellerName} • ${booking.formattedDate} • ${booking.formattedTotal}',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            booking.deliveryAddress,
            style: AppTypography.bodySmall,
          ),
          if (_hasActions) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 10),
            _buildActions(),
          ],
        ],
      ),
    );
  }

  bool get _hasActions {
    if (!isSellerView) return booking.status == OrderStatus.pending;
    return booking.status == OrderStatus.pending ||
        booking.status == OrderStatus.accepted;
  }

  Widget _buildActions() {
    if (!isSellerView) {
      return AppButton(
        label: 'Cancel Order',
        variant: AppButtonVariant.secondary,
        onPressed: () {
          OrdersStore.instance.updateStatus(
            booking.bookingId,
            OrderStatus.cancelled,
          );
        },
      );
    }

    if (booking.status == OrderStatus.pending) {
      return Row(
        children: [
          Expanded(
            child: AppButton(
              label: 'Accept',
              onPressed: () {
                OrdersStore.instance.updateStatus(
                  booking.bookingId,
                  OrderStatus.accepted,
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.secondary,
              onPressed: () {
                OrdersStore.instance.updateStatus(
                  booking.bookingId,
                  OrderStatus.cancelled,
                );
              },
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: 'Mark Delivered',
            onPressed: () {
              OrdersStore.instance.updateStatus(
                booking.bookingId,
                OrderStatus.delivered,
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.secondary,
            onPressed: () {
              OrdersStore.instance.updateStatus(
                booking.bookingId,
                OrderStatus.cancelled,
              );
            },
          ),
        ),
      ],
    );
  }
}
