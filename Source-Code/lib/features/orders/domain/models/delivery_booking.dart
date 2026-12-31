/// Lifecycle statuses for buyer and seller fodder orders.
enum OrderStatus {
  pending('Pending'),
  accepted('Accepted'),
  delivered('Delivered'),
  cancelled('Cancelled');

  const OrderStatus(this.label);

  final String label;
}

/// Domain model representing a fodder delivery booking / order.
class DeliveryBooking {
  const DeliveryBooking({
    required this.bookingId,
    required this.productTitle,
    required this.sellerName,
    required this.quantityKg,
    required this.totalPrice,
    required this.deliveryAddress,
    required this.preferredDate,
    this.status = OrderStatus.pending,
  });

  final String bookingId;
  final String productTitle;
  final String sellerName;
  final int quantityKg;
  final double totalPrice;
  final String deliveryAddress;
  final DateTime preferredDate;
  final OrderStatus status;

  String get formattedDate {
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
    return '${preferredDate.day} ${months[preferredDate.month - 1]} ${preferredDate.year}';
  }

  String get formattedTotal => '₹${totalPrice.toStringAsFixed(2)}';

  DeliveryBooking copyWith({
    OrderStatus? status,
  }) {
    return DeliveryBooking(
      bookingId: bookingId,
      productTitle: productTitle,
      sellerName: sellerName,
      quantityKg: quantityKg,
      totalPrice: totalPrice,
      deliveryAddress: deliveryAddress,
      preferredDate: preferredDate,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'productTitle': productTitle,
      'sellerName': sellerName,
      'quantityKg': quantityKg,
      'totalPrice': totalPrice,
      'deliveryAddress': deliveryAddress,
      'preferredDate': preferredDate.toIso8601String(),
      'status': status.name,
    };
  }

  factory DeliveryBooking.fromMap(Map<String, dynamic> map) {
    final statusName = map['status'] as String?;
    return DeliveryBooking(
      bookingId: (map['bookingId'] as String?) ?? '',
      productTitle: (map['productTitle'] as String?) ?? '',
      sellerName: (map['sellerName'] as String?) ?? '',
      quantityKg: (map['quantityKg'] as num?)?.toInt() ?? 0,
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0.0,
      deliveryAddress: (map['deliveryAddress'] as String?) ?? '',
      preferredDate: DateTime.tryParse(
            (map['preferredDate'] as String?) ?? '',
          ) ??
          DateTime.now(),
      status: OrderStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => OrderStatus.pending,
      ),
    );
  }
}
