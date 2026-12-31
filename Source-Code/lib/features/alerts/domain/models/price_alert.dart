import 'package:flutter/foundation.dart';

import '../../../../core/services/push_notification_service.dart';
import '../../../marketplace/domain/models/fodder_product.dart';

/// Notification generated when a monitored fodder product's price increases.
class PriceAlert {
  const PriceAlert({
    required this.id,
    required this.product,
    required this.previousPrice,
    required this.currentPrice,
    required this.detectedAt,
  });

  final String id;
  final FodderProduct product;
  final double previousPrice;
  final double currentPrice;
  final DateTime detectedAt;

  double get increaseAmount => currentPrice - previousPrice;

  double get increasePercentage =>
      previousPrice > 0 ? ((currentPrice - previousPrice) / previousPrice) * 100 : 0;
}

/// Monitors fodder product prices and emits notifications when prices increase.
class PriceMonitorStore {
  PriceMonitorStore._() {
    for (final product in sampleFodderCatalog) {
      _baselinePrices[product.id] = product.pricePerKg;
    }
  }

  static final PriceMonitorStore instance = PriceMonitorStore._();

  final Map<String, double> _baselinePrices = {};

  final ValueNotifier<Set<String>> monitoredCategories =
      ValueNotifier<Set<String>>({
    FodderCategories.greenFodder,
    FodderCategories.hay,
    FodderCategories.silage,
    FodderCategories.animalFeed,
  });

  final ValueNotifier<List<PriceAlert>> alerts =
      ValueNotifier<List<PriceAlert>>([
    PriceAlert(
      id: 'pa-initial-1',
      product: sampleFodderCatalog[1],
      previousPrice: 16.50,
      currentPrice: 18.00,
      detectedAt: DateTime(2026, 12, 31, 9, 30),
    ),
  ]);

  void toggleCategory(String category) {
    final next = Set<String>.from(monitoredCategories.value);
    if (next.contains(category)) {
      if (next.length > 1) next.remove(category);
    } else {
      next.add(category);
    }
    monitoredCategories.value = next;
  }

  /// Records a product price update and creates a [PriceAlert] if the price increased
  /// for a monitored category.
  void recordPriceUpdate(FodderProduct product) {
    final previous = _baselinePrices[product.id];
    _baselinePrices[product.id] = product.pricePerKg;

    if (previous == null) return;
    if (product.pricePerKg <= previous) return;
    if (!monitoredCategories.value.contains(product.category)) return;

    final alert = PriceAlert(
      id: 'pa-${product.id}-${DateTime.now().millisecondsSinceEpoch}',
      product: product,
      previousPrice: previous,
      currentPrice: product.pricePerKg,
      detectedAt: DateTime.now(),
    );
    alerts.value = [alert, ...alerts.value];
    PushNotificationService.instance.notifyLocal(
      title: 'Price Increase: ${product.title}',
      body:
          '₹${previous.toStringAsFixed(2)} → ₹${product.pricePerKg.toStringAsFixed(2)} / kg',
      topic: NotificationTopics.priceAlerts,
    );
  }

  void dismissAlert(String id) {
    alerts.value = alerts.value.where((a) => a.id != id).toList();
  }
}
