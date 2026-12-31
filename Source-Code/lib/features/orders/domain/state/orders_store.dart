import 'package:flutter/foundation.dart';

import '../../../../core/services/firestore_service.dart';
import '../../../../core/services/push_notification_service.dart';
import '../models/delivery_booking.dart';

/// Shared in-memory store for buyer and seller fodder orders.
class OrdersStore {
  OrdersStore._();

  static final OrdersStore instance = OrdersStore._();

  final ValueNotifier<List<DeliveryBooking>> bookings =
      ValueNotifier<List<DeliveryBooking>>([
    DeliveryBooking(
      bookingId: 'ORD-1042',
      productTitle: 'Fresh Super Napier Grass',
      sellerName: 'GreenValley Farms',
      quantityKg: 250,
      totalPrice: 1125.00,
      deliveryAddress: '42 Pollachi Main Road, Kinathukadavu',
      preferredDate: DateTime(2026, 12, 31),
      status: OrderStatus.pending,
    ),
    DeliveryBooking(
      bookingId: 'ORD-1040',
      productTitle: 'Maize Silage (Vacuum Packed)',
      sellerName: 'Kaveri Fodder Co.',
      quantityKg: 200,
      totalPrice: 1440.00,
      deliveryAddress: '42 Pollachi Main Road, Kinathukadavu',
      preferredDate: DateTime(2026, 12, 30),
      status: OrderStatus.accepted,
    ),
    DeliveryBooking(
      bookingId: 'ORD-1038',
      productTitle: 'Organic Alfalfa Hay Bales',
      sellerName: 'Sunrise Agro',
      quantityKg: 100,
      totalPrice: 1800.00,
      deliveryAddress: '42 Pollachi Main Road, Kinathukadavu',
      preferredDate: DateTime(2026, 12, 28),
      status: OrderStatus.delivered,
    ),
    DeliveryBooking(
      bookingId: 'ORD-1035',
      productTitle: 'Dairy Mineral Animal Feed',
      sellerName: 'Cauvery Feeds',
      quantityKg: 50,
      totalPrice: 1300.00,
      deliveryAddress: '42 Pollachi Main Road, Kinathukadavu',
      preferredDate: DateTime(2026, 12, 26),
      status: OrderStatus.cancelled,
    ),
  ]);

  void addBooking(DeliveryBooking booking) {
    bookings.value = [booking, ...bookings.value];
    FirestoreService.instance.saveBooking(booking);
    PushNotificationService.instance.notifyLocal(
      title: 'Booking Confirmed (${booking.bookingId})',
      body: '${booking.productTitle} • ${booking.quantityKg} kg',
      topic: NotificationTopics.bookingUpdates,
    );
  }

  void updateStatus(String bookingId, OrderStatus status) {
    bookings.value = bookings.value
        .map((b) => b.bookingId == bookingId ? b.copyWith(status: status) : b)
        .toList();
    FirestoreService.instance.updateBookingStatus(bookingId, status);
    PushNotificationService.instance.notifyLocal(
      title: 'Order $bookingId ${status.label}',
      body: 'Your order status changed to ${status.label}.',
      topic: NotificationTopics.bookingUpdates,
    );
  }
}
