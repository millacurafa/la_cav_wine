import '../models/wine_model.dart';
import '../services/supabase_service.dart';

class CellarWineModel {
  final String id;
  final String cellarId;
  final WineModel wine;
  final int quantity;
  final double? purchasePrice;
  final DateTime? purchaseDate;
  final DateTime? drinkFrom;
  final DateTime? drinkUntil;
  final String? storageNotes;
  final DateTime createdAt;

  CellarWineModel({
    required this.id,
    required this.cellarId,
    required this.wine,
    required this.quantity,
    this.purchasePrice,
    this.purchaseDate,
    this.drinkFrom,
    this.drinkUntil,
    this.storageNotes,
    required this.createdAt,
  });

  factory CellarWineModel.fromJson(Map<String, dynamic> json) {
    return CellarWineModel(
      id: json['id'] as String,
      cellarId: json['cellar_id'] as String,
      wine: WineModel.fromJson(json['wines']),
      quantity: json['quantity'] as int,
      purchasePrice: json['purchase_price'] != null
          ? (json['purchase_price'] as num).toDouble()
          : null,
      purchaseDate: json['purchase_date'] != null
          ? DateTime.parse(json['purchase_date'] as String)
          : null,
      drinkFrom: json['drink_from'] != null
          ? DateTime.parse(json['drink_from'] as String)
          : null,
      drinkUntil: json['drink_until'] != null
          ? DateTime.parse(json['drink_until'] as String)
          : null,
      storageNotes: json['storage_notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  String get formattedPurchasePrice =>
      purchasePrice != null ? '\$ ${purchasePrice!.toStringAsFixed(0)}' : 'N/A';

  bool get isReadyToDrink {
    if (drinkFrom == null) return true;
    return DateTime.now().isAfter(drinkFrom!);
  }

  bool get shouldDrinkSoon {
    if (drinkUntil == null) return false;
    final daysUntilExpiry = drinkUntil!.difference(DateTime.now()).inDays;
    return daysUntilExpiry <= 365 && daysUntilExpiry > 0; // Within a year
  }
}

class VirtualCellarModel {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String visibility;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? wineCount;

  VirtualCellarModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.visibility,
    required this.createdAt,
    required this.updatedAt,
    this.wineCount,
  });

  factory VirtualCellarModel.fromJson(Map<String, dynamic> json) {
    return VirtualCellarModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      visibility: json['visibility'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      wineCount: json['wine_count'] as int?,
    );
  }
}

class CellarService {
  static final CellarService _instance = CellarService._internal();
  factory CellarService() => _instance;
  CellarService._internal();

  final _client = SupabaseService.instance.client;

  /// Get user's virtual cellars
  Future<List<VirtualCellarModel>> getUserCellars(String userId) async {
    try {
      final response = await _client
          .from('virtual_cellars')
          .select('*')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return response
          .map<VirtualCellarModel>((json) => VirtualCellarModel.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to fetch cellars: $error');
    }
  }

  /// Get default user cellar
  Future<VirtualCellarModel> getUserDefaultCellar(String userId) async {
    try {
      final response = await _client
          .from('virtual_cellars')
          .select('*')
          .eq('user_id', userId)
          .eq('name', 'Mi Cava Personal')
          .single();

      return VirtualCellarModel.fromJson(response);
    } catch (error) {
      // Create default cellar if it doesn't exist
      return await createCellar(
          userId, 'Mi Cava Personal', 'Mi colección personal de vinos');
    }
  }

  /// Create new virtual cellar
  Future<VirtualCellarModel> createCellar(
      String userId, String name, String? description) async {
    try {
      final response = await _client
          .from('virtual_cellars')
          .insert({
            'user_id': userId,
            'name': name,
            'description': description,
          })
          .select()
          .single();

      return VirtualCellarModel.fromJson(response);
    } catch (error) {
      throw Exception('Failed to create cellar: $error');
    }
  }

  /// Update cellar details
  Future<VirtualCellarModel> updateCellar(
    String cellarId, {
    String? name,
    String? description,
    String? visibility,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (visibility != null) updates['visibility'] = visibility;

      final response = await _client
          .from('virtual_cellars')
          .update(updates)
          .eq('id', cellarId)
          .select()
          .single();

      return VirtualCellarModel.fromJson(response);
    } catch (error) {
      throw Exception('Failed to update cellar: $error');
    }
  }

  /// Delete cellar
  Future<void> deleteCellar(String cellarId) async {
    try {
      await _client.from('virtual_cellars').delete().eq('id', cellarId);
    } catch (error) {
      throw Exception('Failed to delete cellar: $error');
    }
  }

  /// Get wines in cellar
  Future<List<CellarWineModel>> getCellarWines(String cellarId) async {
    try {
      final response = await _client
          .from('cellar_wines')
          .select('*, wines(*, wineries(*))')
          .eq('cellar_id', cellarId)
          .order('created_at', ascending: false);

      return response
          .map<CellarWineModel>((json) => CellarWineModel.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to fetch cellar wines: $error');
    }
  }

  /// Add wine to cellar
  Future<CellarWineModel> addWineToCellar(
    String cellarId,
    String wineId, {
    int quantity = 1,
    double? purchasePrice,
    DateTime? purchaseDate,
    DateTime? drinkFrom,
    DateTime? drinkUntil,
    String? storageNotes,
  }) async {
    try {
      final response = await _client
          .from('cellar_wines')
          .upsert({
            'cellar_id': cellarId,
            'wine_id': wineId,
            'quantity': quantity,
            'purchase_price': purchasePrice,
            'purchase_date': purchaseDate?.toIso8601String(),
            'drink_from': drinkFrom?.toIso8601String(),
            'drink_until': drinkUntil?.toIso8601String(),
            'storage_notes': storageNotes,
          })
          .select('*, wines(*, wineries(*))')
          .single();

      return CellarWineModel.fromJson(response);
    } catch (error) {
      throw Exception('Failed to add wine to cellar: $error');
    }
  }

  /// Update wine in cellar
  Future<CellarWineModel> updateCellarWine(
    String cellarWineId, {
    int? quantity,
    double? purchasePrice,
    DateTime? purchaseDate,
    DateTime? drinkFrom,
    DateTime? drinkUntil,
    String? storageNotes,
  }) async {
    try {
      final updates = <String, dynamic>{};

      if (quantity != null) updates['quantity'] = quantity;
      if (purchasePrice != null) updates['purchase_price'] = purchasePrice;
      if (purchaseDate != null) {
        updates['purchase_date'] = purchaseDate.toIso8601String();
      }
      if (drinkFrom != null) {
        updates['drink_from'] = drinkFrom.toIso8601String();
      }
      if (drinkUntil != null) {
        updates['drink_until'] = drinkUntil.toIso8601String();
      }
      if (storageNotes != null) updates['storage_notes'] = storageNotes;

      final response = await _client
          .from('cellar_wines')
          .update(updates)
          .eq('id', cellarWineId)
          .select('*, wines(*, wineries(*))')
          .single();

      return CellarWineModel.fromJson(response);
    } catch (error) {
      throw Exception('Failed to update cellar wine: $error');
    }
  }

  /// Remove wine from cellar
  Future<void> removeWineFromCellar(String cellarWineId) async {
    try {
      await _client.from('cellar_wines').delete().eq('id', cellarWineId);
    } catch (error) {
      throw Exception('Failed to remove wine from cellar: $error');
    }
  }

  /// Get cellar statistics
  Future<Map<String, dynamic>> getCellarStatistics(String cellarId) async {
    try {
      final wines = await getCellarWines(cellarId);

      final totalBottles =
          wines.fold<int>(0, (sum, wine) => sum + wine.quantity);
      final totalValue = wines.fold<double>(0, (sum, wine) {
        final price = wine.purchasePrice ?? wine.wine.price;
        return sum + (price * wine.quantity);
      });

      final winesByType = <String, int>{};
      final winesByCategory = <String, int>{};
      final winesByWinery = <String, int>{};

      for (final wine in wines) {
        // By type
        final type = wine.wine.typeDisplay;
        winesByType[type] = (winesByType[type] ?? 0) + wine.quantity;

        // By category
        final category = wine.wine.categoryDisplay;
        winesByCategory[category] =
            (winesByCategory[category] ?? 0) + wine.quantity;

        // By winery
        final winery = wine.wine.wineryName;
        winesByWinery[winery] = (winesByWinery[winery] ?? 0) + wine.quantity;
      }

      final readyToDrink = wines.where((wine) => wine.isReadyToDrink).length;
      final shouldDrinkSoon =
          wines.where((wine) => wine.shouldDrinkSoon).length;

      return {
        'total_wines': wines.length,
        'total_bottles': totalBottles,
        'total_value': totalValue,
        'wines_by_type': winesByType,
        'wines_by_category': winesByCategory,
        'wines_by_winery': winesByWinery,
        'ready_to_drink': readyToDrink,
        'should_drink_soon': shouldDrinkSoon,
        'average_rating': wines.fold<double>(
                0, (sum, wine) => sum + wine.wine.averageRating) /
            wines.length,
      };
    } catch (error) {
      throw Exception('Failed to get cellar statistics: $error');
    }
  }

  /// Filter cellar wines
  Future<List<CellarWineModel>> filterCellarWines(
    String cellarId, {
    String? wineType,
    String? category,
    String? winery,
    bool? readyToDrink,
    bool? shouldDrinkSoon,
  }) async {
    try {
      final allWines = await getCellarWines(cellarId);

      return allWines.where((wine) {
        if (wineType != null && wine.wine.wineType != wineType) return false;
        if (category != null && wine.wine.category != category) return false;
        if (winery != null && wine.wine.wineryName != winery) return false;
        if (readyToDrink != null && wine.isReadyToDrink != readyToDrink) {
          return false;
        }
        if (shouldDrinkSoon != null && wine.shouldDrinkSoon != shouldDrinkSoon) {
          return false;
        }

        return true;
      }).toList();
    } catch (error) {
      throw Exception('Failed to filter cellar wines: $error');
    }
  }

  /// Export cellar data
  Future<Map<String, dynamic>> exportCellarData(String cellarId) async {
    try {
      final cellar = await _client
          .from('virtual_cellars')
          .select('*')
          .eq('id', cellarId)
          .single();

      final wines = await getCellarWines(cellarId);
      final statistics = await getCellarStatistics(cellarId);

      return {
        'cellar': cellar,
        'wines': wines
            .map((wine) => {
                  'wine_name': wine.wine.name,
                  'winery': wine.wine.wineryName,
                  'type': wine.wine.typeDisplay,
                  'vintage': wine.wine.vintageYear,
                  'quantity': wine.quantity,
                  'purchase_price': wine.formattedPurchasePrice,
                  'purchase_date': wine.purchaseDate?.toIso8601String(),
                  'drink_from': wine.drinkFrom?.toIso8601String(),
                  'drink_until': wine.drinkUntil?.toIso8601String(),
                  'storage_notes': wine.storageNotes,
                  'rating': wine.wine.ratingText,
                })
            .toList(),
        'statistics': statistics,
        'exported_at': DateTime.now().toIso8601String(),
      };
    } catch (error) {
      throw Exception('Failed to export cellar data: $error');
    }
  }
}
