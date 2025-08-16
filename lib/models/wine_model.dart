class WineModel {
  final String id;
  final String name;
  final String wineryId;
  final String wineryName;
  final String region;
  final String wineType;
  final String category;
  final int vintageYear;
  final double? alcoholContent;
  final String? description;
  final String? tastingNotes;
  final List<String> foodPairings;
  final int? servingTemperatureMin;
  final int? servingTemperatureMax;
  final double price;
  final String? imageUrl;
  final double averageRating;
  final int totalRatings;
  final int stockQuantity;
  final DateTime createdAt;
  final DateTime updatedAt;

  WineModel({
    required this.id,
    required this.name,
    required this.wineryId,
    required this.wineryName,
    required this.region,
    required this.wineType,
    required this.category,
    required this.vintageYear,
    this.alcoholContent,
    this.description,
    this.tastingNotes,
    required this.foodPairings,
    this.servingTemperatureMin,
    this.servingTemperatureMax,
    required this.price,
    this.imageUrl,
    required this.averageRating,
    required this.totalRatings,
    required this.stockQuantity,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WineModel.fromJson(Map<String, dynamic> json) {
    return WineModel(
      id: json['id'] as String,
      name: json['name'] as String,
      wineryId: json['winery_id'] as String,
      wineryName: json['wineries']?['name'] as String? ?? 'Unknown Winery',
      region: json['wineries']?['region'] as String? ?? 'Unknown Region',
      wineType: json['wine_type'] as String,
      category: json['category'] as String,
      vintageYear: json['vintage_year'] as int,
      alcoholContent: json['alcohol_content'] != null
          ? (json['alcohol_content'] as num).toDouble()
          : null,
      description: json['description'] as String?,
      tastingNotes: json['tasting_notes'] as String?,
      foodPairings: json['food_pairings'] != null
          ? List<String>.from(json['food_pairings'] as List)
          : [],
      servingTemperatureMin: json['serving_temperature_min'] as int?,
      servingTemperatureMax: json['serving_temperature_max'] as int?,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      averageRating: json['average_rating'] != null
          ? (json['average_rating'] as num).toDouble()
          : 0.0,
      totalRatings: json['total_ratings'] as int? ?? 0,
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'winery_id': wineryId,
      'wine_type': wineType,
      'category': category,
      'vintage_year': vintageYear,
      'alcohol_content': alcoholContent,
      'description': description,
      'tasting_notes': tastingNotes,
      'food_pairings': foodPairings,
      'serving_temperature_min': servingTemperatureMin,
      'serving_temperature_max': servingTemperatureMax,
      'price': price,
      'image_url': imageUrl,
      'average_rating': averageRating,
      'total_ratings': totalRatings,
      'stock_quantity': stockQuantity,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper getters for display
  String get formattedPrice => '\$ ${price.toStringAsFixed(0)}';
  String get typeDisplay =>
      wineType.replaceFirst(wineType[0], wineType[0].toUpperCase());
  String get categoryDisplay => category
      .replaceAll('_', ' ')
      .split(' ')
      .map((e) => '${e[0].toUpperCase()}${e.substring(1)}')
      .join(' ');
  bool get isInStock => stockQuantity > 0;
  String get ratingText =>
      averageRating > 0 ? averageRating.toStringAsFixed(1) : 'Sin calificación';
}

class WineryModel {
  final String id;
  final String name;
  final String region;
  final String country;
  final String? description;
  final int? establishedYear;
  final String? websiteUrl;
  final String? imageUrl;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  WineryModel({
    required this.id,
    required this.name,
    required this.region,
    required this.country,
    this.description,
    this.establishedYear,
    this.websiteUrl,
    this.imageUrl,
    this.latitude,
    this.longitude,
    required this.createdAt,
  });

  factory WineryModel.fromJson(Map<String, dynamic> json) {
    return WineryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      region: json['region'] as String,
      country: json['country'] as String? ?? 'Chile',
      description: json['description'] as String?,
      establishedYear: json['established_year'] as int?,
      websiteUrl: json['website_url'] as String?,
      imageUrl: json['image_url'] as String?,
      latitude: json['latitude'] != null
          ? (json['latitude'] as num).toDouble()
          : null,
      longitude: json['longitude'] != null
          ? (json['longitude'] as num).toDouble()
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'region': region,
      'country': country,
      'description': description,
      'established_year': establishedYear,
      'website_url': websiteUrl,
      'image_url': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class UserProfileModel {
  final String id;
  final String email;
  final String fullName;
  final String role;
  final String? avatarUrl;
  final String? location;
  final String? bio;
  final List<String> winePreferences;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfileModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.avatarUrl,
    this.location,
    this.bio,
    required this.winePreferences,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      role: json['role'] as String,
      avatarUrl: json['avatar_url'] as String?,
      location: json['location'] as String?,
      bio: json['bio'] as String?,
      winePreferences: json['wine_preferences'] != null
          ? List<String>.from(json['wine_preferences'] as List)
          : [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role,
      'avatar_url': avatarUrl,
      'location': location,
      'bio': bio,
      'wine_preferences': winePreferences,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
