/// Contribution by an individual farmer in a [GroupOrder].
class GroupOrderMember {
  const GroupOrderMember({
    required this.farmerName,
    required this.quantityKg,
  });

  final String farmerName;
  final int quantityKg;

  Map<String, dynamic> toMap() {
    return {
      'farmerName': farmerName,
      'quantityKg': quantityKg,
    };
  }

  factory GroupOrderMember.fromMap(Map<String, dynamic> map) {
    return GroupOrderMember(
      farmerName: (map['farmerName'] as String?) ?? '',
      quantityKg: (map['quantityKg'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Shared bulk fodder order created and joined by nearby farmers.
class GroupOrder {
  const GroupOrder({
    required this.id,
    required this.productTitle,
    required this.category,
    required this.sellerName,
    required this.location,
    required this.unitPricePerKg,
    required this.targetQuantityKg,
    required this.members,
  });

  final String id;
  final String productTitle;
  final String category;
  final String sellerName;
  final String location;
  final double unitPricePerKg;
  final int targetQuantityKg;
  final List<GroupOrderMember> members;

  int get combinedQuantityKg =>
      members.fold(0, (sum, member) => sum + member.quantityKg);

  int get participantCount => members.length;

  double get progress => targetQuantityKg > 0
      ? (combinedQuantityKg / targetQuantityKg).clamp(0.0, 1.0)
      : 0.0;

  bool get isTargetReached => combinedQuantityKg >= targetQuantityKg;

  GroupOrder copyWith({
    List<GroupOrderMember>? members,
  }) {
    return GroupOrder(
      id: id,
      productTitle: productTitle,
      category: category,
      sellerName: sellerName,
      location: location,
      unitPricePerKg: unitPricePerKg,
      targetQuantityKg: targetQuantityKg,
      members: members ?? this.members,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productTitle': productTitle,
      'category': category,
      'sellerName': sellerName,
      'location': location,
      'unitPricePerKg': unitPricePerKg,
      'targetQuantityKg': targetQuantityKg,
      'members': members.map((m) => m.toMap()).toList(),
    };
  }

  factory GroupOrder.fromMap(Map<String, dynamic> map) {
    final rawMembers = map['members'] as List? ?? const [];
    return GroupOrder(
      id: (map['id'] as String?) ?? '',
      productTitle: (map['productTitle'] as String?) ?? '',
      category: (map['category'] as String?) ?? '',
      sellerName: (map['sellerName'] as String?) ?? '',
      location: (map['location'] as String?) ?? '',
      unitPricePerKg: (map['unitPricePerKg'] as num?)?.toDouble() ?? 0.0,
      targetQuantityKg: (map['targetQuantityKg'] as num?)?.toInt() ?? 0,
      members: rawMembers
          .whereType<Map<String, dynamic>>()
          .map(GroupOrderMember.fromMap)
          .toList(),
    );
  }
}
