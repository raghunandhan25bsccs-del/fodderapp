import '../../../marketplace/domain/models/fodder_product.dart';

/// Severity level for a fodder shortage alert.
enum AlertSeverity {
  critical('Critical'),
  warning('Low Stock');

  const AlertSeverity(this.label);

  final String label;
}

/// Alert generated when fodder availability drops below threshold or becomes
/// unavailable in a selected location.
class ShortageAlert {
  const ShortageAlert({
    required this.id,
    required this.title,
    required this.location,
    required this.severity,
    required this.message,
    this.product,
  });

  final String id;
  final String title;
  final String location;
  final AlertSeverity severity;
  final String message;
  final FodderProduct? product;
}

/// Evaluates [FodderProduct] availability across selected locations.
class ShortageAlertEvaluator {
  ShortageAlertEvaluator._();

  static const int defaultLowStockThresholdKg = 500;

  static List<ShortageAlert> evaluate(
    List<FodderProduct> products, {
    required Set<String> selectedLocations,
    int lowStockThresholdKg = defaultLowStockThresholdKg,
  }) {
    final alerts = <ShortageAlert>[];
    final locationsToCheck = selectedLocations.isEmpty
        ? FodderLocations.values
            .where((loc) => loc != FodderLocations.all)
            .toSet()
        : selectedLocations;

    for (final product in products) {
      if (!locationsToCheck.contains(product.city)) continue;

      if (!product.isAvailable) {
        alerts.add(
          ShortageAlert(
            id: 'unavailable-${product.id}',
            title: product.title,
            location: product.city,
            severity: AlertSeverity.critical,
            message:
                '${product.sellerName} marked this listing unavailable in ${product.city}.',
            product: product,
          ),
        );
      } else if (product.availableKg <= lowStockThresholdKg) {
        alerts.add(
          ShortageAlert(
            id: 'low-${product.id}',
            title: product.title,
            location: product.city,
            severity: AlertSeverity.warning,
            message:
                'Only ${product.availableKg} kg remaining from ${product.sellerName} in ${product.city}.',
            product: product,
          ),
        );
      }
    }

    for (final location in locationsToCheck) {
      final hasAvailableInLocation = products.any(
        (p) => p.city == location && p.isAvailable && p.availableKg > 0,
      );
      if (!hasAvailableInLocation) {
        alerts.add(
          ShortageAlert(
            id: 'empty-$location',
            title: 'No Fodder Available',
            location: location,
            severity: AlertSeverity.critical,
            message:
                'No active fodder suppliers are currently available in $location.',
          ),
        );
      }
    }

    return alerts;
  }
}
