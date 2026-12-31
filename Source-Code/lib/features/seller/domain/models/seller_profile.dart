/// Domain model representing a registered fodder seller's farm, contact, and location details.
class SellerProfile {
  const SellerProfile({
    required this.farmName,
    required this.farmSizeAcres,
    required this.fodderTypes,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.pincode,
  });

  final String farmName;
  final String farmSizeAcres;
  final List<String> fodderTypes;
  final String ownerName;
  final String phone;
  final String email;
  final String address;
  final String city;
  final String pincode;

  Map<String, dynamic> toMap() {
    return {
      'farmName': farmName,
      'farmSizeAcres': farmSizeAcres,
      'fodderTypes': fodderTypes,
      'ownerName': ownerName,
      'phone': phone,
      'email': email,
      'address': address,
      'city': city,
      'pincode': pincode,
    };
  }

  factory SellerProfile.fromMap(Map<String, dynamic> map) {
    return SellerProfile(
      farmName: (map['farmName'] as String?) ?? '',
      farmSizeAcres: (map['farmSizeAcres'] as String?) ?? '',
      fodderTypes: List<String>.from(map['fodderTypes'] as List? ?? const []),
      ownerName: (map['ownerName'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      city: (map['city'] as String?) ?? '',
      pincode: (map['pincode'] as String?) ?? '',
    );
  }
}
