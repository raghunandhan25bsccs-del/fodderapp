import 'package:flutter/foundation.dart';

import '../../../../core/services/firestore_service.dart';
import '../../../alerts/domain/models/price_alert.dart';
import '../models/fodder_product.dart';

/// Shared in-memory catalog store so seller-added products appear immediately
/// in both [MarketplacePage] and [SellerProductsPage].
class MarketplaceCatalog {
  MarketplaceCatalog._();

  static final MarketplaceCatalog instance = MarketplaceCatalog._();

  final ValueNotifier<List<FodderProduct>> products =
      ValueNotifier<List<FodderProduct>>(List.of(sampleFodderCatalog));

  void addProduct(FodderProduct product) {
    products.value = [product, ...products.value];
    PriceMonitorStore.instance.recordPriceUpdate(product);
    FirestoreService.instance.saveProduct(product);
  }

  void updateProduct(FodderProduct updated) {
    products.value = products.value
        .map((p) => p.id == updated.id ? updated : p)
        .toList();
    PriceMonitorStore.instance.recordPriceUpdate(updated);
    FirestoreService.instance.saveProduct(updated);
  }

  void toggleAvailability(String id) {
    FodderProduct? toggled;
    products.value = products.value.map((p) {
      if (p.id != id) return p;
      toggled = p.copyWith(isAvailable: !p.isAvailable);
      return toggled!;
    }).toList();
    if (toggled != null) {
      FirestoreService.instance.saveProduct(toggled!);
    }
  }

  void removeProduct(String id) {
    products.value = products.value.where((p) => p.id != id).toList();
    FirestoreService.instance.deleteProduct(id);
  }
}
