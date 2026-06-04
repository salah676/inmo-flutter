class Property {
  final int id;
  final String title;
  final String description;
  final double price;
  final String currency;
  final String propertyType;
  final String offerType;
  final int bedrooms;
  final int bathrooms;
  final double areaSqm;
  final String? locationCity;
  final String? locationAddress;
  final double? latitude;
  final double? longitude;
  final String? legalStatus;
  final List<String> images;
  final List<String> amenities;
  final bool verifiedListing;
  final bool isPremium;
  final bool featured;
  final String status;
  final int viewsCount;
  final String? agentName;
  final String? agentPhone;
  final String? agentAvatar;
  final String? energyScore;
  final String? createdAt;

  Property({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.currency = 'MAD',
    required this.propertyType,
    required this.offerType,
    this.bedrooms = 0,
    this.bathrooms = 0,
    this.areaSqm = 0,
    this.locationCity,
    this.locationAddress,
    this.latitude,
    this.longitude,
    this.legalStatus,
    this.images = const [],
    this.amenities = const [],
    this.verifiedListing = false,
    this.isPremium = false,
    this.featured = false,
    this.status = 'available',
    this.viewsCount = 0,
    this.agentName,
    this.agentPhone,
    this.agentAvatar,
    this.energyScore,
    this.createdAt,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'MAD',
      propertyType: json['property_type'] ?? '',
      offerType: json['offer_type'] ?? 'sale',
      bedrooms: json['bedrooms'] ?? 0,
      bathrooms: json['bathrooms'] ?? 0,
      areaSqm: (json['area_sqm'] ?? 0).toDouble(),
      locationCity: json['location_city'],
      locationAddress: json['location_address'],
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      legalStatus: json['legal_status'],
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      amenities: json['amenities'] != null ? List<String>.from(json['amenities']) : [],
      verifiedListing: json['verified_listing'] ?? false,
      isPremium: json['is_premium'] ?? false,
      featured: json['featured'] ?? false,
      status: json['status'] ?? 'available',
      viewsCount: json['views_count'] ?? 0,
      agentName: json['agent_name'],
      agentPhone: json['agent_phone'],
      agentAvatar: json['agent_avatar'],
      energyScore: json['energy_score'],
      createdAt: json['created_at'],
    );
  }

  String get priceFormatted {
    if (currency == 'MAD') {
      return '${price.toStringAsFixed(0)} MAD';
    }
    return '${price.toStringAsFixed(0)} $currency';
  }

  String get typeLabel {
    final types = {
      'house': 'Casa',
      'apartment': 'Apartamento',
      'villa': 'Villa',
      'penthouse': 'Ático',
      'studio': 'Estudio',
      'land': 'Terreno',
      'commercial': 'Local Comercial',
      'office': 'Oficina',
      'garage': 'Garaje',
      'industrial': 'Nave Industrial',
      'building': 'Edificio',
    };
    return types[propertyType] ?? propertyType;
  }

  String get offerLabel => offerType == 'rent' ? 'Alquiler' : 'Venta';

  bool get isForRent => offerType == 'rent';
}
