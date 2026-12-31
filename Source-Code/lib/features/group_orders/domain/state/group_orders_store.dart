import 'package:flutter/foundation.dart';

import '../../../../core/services/firestore_service.dart';
import '../../../marketplace/domain/models/fodder_product.dart';
import '../models/group_order.dart';

/// Shared in-memory store for nearby farmer group orders.
class GroupOrdersStore {
  GroupOrdersStore._();

  static final GroupOrdersStore instance = GroupOrdersStore._();

  final ValueNotifier<List<GroupOrder>> groupOrders =
      ValueNotifier<List<GroupOrder>>([
    const GroupOrder(
      id: 'GRP-201',
      productTitle: 'Fresh Super Napier Grass',
      category: FodderCategories.greenFodder,
      sellerName: 'GreenValley Farms',
      location: FodderLocations.pollachi,
      unitPricePerKg: 3.85,
      targetQuantityKg: 1000,
      members: [
        GroupOrderMember(farmerName: 'Kaveri Dairy', quantityKg: 350),
        GroupOrderMember(farmerName: 'Sri Murugan Farm', quantityKg: 300),
      ],
    ),
    const GroupOrder(
      id: 'GRP-202',
      productTitle: 'Maize Silage (Vacuum Packed)',
      category: FodderCategories.silage,
      sellerName: 'Kaveri Fodder Co.',
      location: FodderLocations.sulur,
      unitPricePerKg: 6.40,
      targetQuantityKg: 800,
      members: [
        GroupOrderMember(farmerName: 'Anand Cattle Farm', quantityKg: 400),
      ],
    ),
  ]);

  void createGroupOrder(GroupOrder order) {
    groupOrders.value = [order, ...groupOrders.value];
    FirestoreService.instance.saveGroupOrder(order);
  }

  void joinGroupOrder(String groupId, GroupOrderMember member) {
    groupOrders.value = groupOrders.value.map((group) {
      if (group.id != groupId) return group;
      return group.copyWith(members: [...group.members, member]);
    }).toList();
    FirestoreService.instance.addGroupOrderMember(groupId, member);
  }
}
