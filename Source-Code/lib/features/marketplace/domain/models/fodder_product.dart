/// Supported fodder product categories for filtering.
class FodderCategories {
  FodderCategories._();

  static const String all = 'All';
  static const String greenFodder = 'Green Fodder';
  static const String hay = 'Hay';
  static const String silage = 'Silage';
  static const String animalFeed = 'Animal Feed';

  static const List<String> values = [
    all,
    greenFodder,
    hay,
    silage,
    animalFeed,
  ];
}

/// Supported locations for marketplace filtering.
class FodderLocations {
  FodderLocations._();

  static const String all = 'All Locations';
  static const String pollachi = 'Pollachi';
  static const String udumalpet = 'Udumalpet';
  static const String sulur = 'Sulur';
  static const String annur = 'Annur';

  static const List<String> values = [
    all,
    pollachi,
    udumalpet,
    sulur,
    annur,
  ];
}

/// Domain model representing a fodder product and its seller details.
class FodderProduct {
  const FodderProduct({
    required this.id,
    required this.title,
    required this.category,
    required this.pricePerKg,
    required this.availableKg,
    required this.imageUrl,
    this.galleryImages = const [],
    required this.description,
    required this.sellerName,
    required this.city,
    required this.sellerLocation,
    required this.sellerPhone,
    required this.sellerRating,
    this.isVerifiedSeller = true,
    this.isAvailable = true,
  });

  final String id;
  final String title;
  final String category;
  final double pricePerKg;
  final int availableKg;
  final String imageUrl;
  final List<String> galleryImages;
  final String description;
  final String sellerName;
  final String city;
  final String sellerLocation;
  final String sellerPhone;
  final double sellerRating;
  final bool isVerifiedSeller;
  final bool isAvailable;

  String get formattedPrice => '₹${pricePerKg.toStringAsFixed(2)} / kg';

  List<String> get images =>
      galleryImages.isNotEmpty ? galleryImages : [imageUrl];

  FodderProduct copyWith({
    String? title,
    String? category,
    double? pricePerKg,
    int? availableKg,
    String? imageUrl,
    List<String>? galleryImages,
    String? description,
    String? city,
    String? sellerLocation,
    bool? isAvailable,
  }) {
    return FodderProduct(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      availableKg: availableKg ?? this.availableKg,
      imageUrl: imageUrl ?? this.imageUrl,
      galleryImages: galleryImages ?? this.galleryImages,
      description: description ?? this.description,
      sellerName: sellerName,
      city: city ?? this.city,
      sellerLocation: sellerLocation ?? this.sellerLocation,
      sellerPhone: sellerPhone,
      sellerRating: sellerRating,
      isVerifiedSeller: isVerifiedSeller,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'pricePerKg': pricePerKg,
      'availableKg': availableKg,
      'imageUrl': imageUrl,
      'galleryImages': galleryImages,
      'description': description,
      'sellerName': sellerName,
      'city': city,
      'sellerLocation': sellerLocation,
      'sellerPhone': sellerPhone,
      'sellerRating': sellerRating,
      'isVerifiedSeller': isVerifiedSeller,
      'isAvailable': isAvailable,
    };
  }

  factory FodderProduct.fromMap(Map<String, dynamic> map) {
    return FodderProduct(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      category: (map['category'] as String?) ?? FodderCategories.greenFodder,
      pricePerKg: (map['pricePerKg'] as num?)?.toDouble() ?? 0.0,
      availableKg: (map['availableKg'] as num?)?.toInt() ?? 0,
      imageUrl: (map['imageUrl'] as String?) ?? '',
      galleryImages:
          List<String>.from(map['galleryImages'] as List? ?? const []),
      description: (map['description'] as String?) ?? '',
      sellerName: (map['sellerName'] as String?) ?? '',
      city: (map['city'] as String?) ?? FodderLocations.pollachi,
      sellerLocation: (map['sellerLocation'] as String?) ?? '',
      sellerPhone: (map['sellerPhone'] as String?) ?? '',
      sellerRating: (map['sellerRating'] as num?)?.toDouble() ?? 5.0,
      isVerifiedSeller: (map['isVerifiedSeller'] as bool?) ?? true,
      isAvailable: (map['isAvailable'] as bool?) ?? true,
    );
  }
}

/// Sample marketplace catalog for FodderFinder.
const List<FodderProduct> sampleFodderCatalog = [
  FodderProduct(
    id: 'ff-01',
    title: 'Fresh Super Napier Grass',
    category: FodderCategories.greenFodder,
    pricePerKg: 4.50,
    availableKg: 1200,
    imageUrl: 'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=800',
    galleryImages: [
      'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=800',
      'https://images.unsplash.com/photo-1500595046743-cd271d694d30?w=800',
      'https://images.unsplash.com/photo-1464226184884-fa280b87c399?w=800',
    ],
    description:
        'Chaffed and freshly harvested Super Napier grass rich in crude protein for dairy cattle.',
    sellerName: 'GreenValley Farms',
    city: FodderLocations.pollachi,
    sellerLocation: 'Pollachi • 4.2 km away',
    sellerPhone: '+91 98765 43210',
    sellerRating: 4.8,
  ),
  FodderProduct(
    id: 'ff-02',
    title: 'Organic Alfalfa Hay Bales',
    category: FodderCategories.hay,
    pricePerKg: 18.00,
    availableKg: 450,
    imageUrl: 'https://images.unsplash.com/photo-1500595046743-cd271d694d30?w=800',
    description:
        'Sun-cured, low-moisture alfalfa hay bales packed for long storage and high digestibility.',
    sellerName: 'Sunrise Agro',
    city: FodderLocations.udumalpet,
    sellerLocation: 'Udumalpet • 8.7 km away',
    sellerPhone: '+91 98422 11890',
    sellerRating: 4.7,
  ),
  FodderProduct(
    id: 'ff-03',
    title: 'Maize Silage (Vacuum Packed)',
    category: FodderCategories.silage,
    pricePerKg: 7.20,
    availableKg: 900,
    imageUrl: 'https://images.unsplash.com/photo-1625246333195-78d9c38ad449?w=800',
    description:
        'Fermented whole-plant maize silage in airtight 50 kg bags for year-round milk yield support.',
    sellerName: 'Kaveri Fodder Co.',
    city: FodderLocations.sulur,
    sellerLocation: 'Sulur • 11.5 km away',
    sellerPhone: '+91 94431 77654',
    sellerRating: 4.9,
  ),
  FodderProduct(
    id: 'ff-04',
    title: 'Dairy Mineral Animal Feed',
    category: FodderCategories.animalFeed,
    pricePerKg: 26.00,
    availableKg: 300,
    imageUrl: 'https://images.unsplash.com/photo-1464226184884-fa280b87c399?w=800',
    description:
        'Balanced grain and mineral animal feed formulated for lactating cows and buffaloes.',
    sellerName: 'Cauvery Feeds',
    city: FodderLocations.annur,
    sellerLocation: 'Annur • 14.0 km away',
    sellerPhone: '+91 97890 33211',
    sellerRating: 4.6,
  ),
];
