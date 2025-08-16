import '../models/wine_model.dart';
import '../services/supabase_service.dart';

class WineService {
  static final WineService _instance = WineService._internal();
  factory WineService() => _instance;
  WineService._internal();

  final _client = SupabaseService.instance.client;

  /// Get all wines with winery information
  Future<List<WineModel>> getAllWines({
    String? wineType,
    String? region,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    int? limit,
    int? offset,
    String sortBy = 'created_at',
    bool ascending = false,
  }) async {
    try {
      var query = _client
          .from('wines')
          .select('*, wineries(*)')
          .eq('stock_quantity', 0); // Only wines in stock

      // Apply filters
      if (wineType != null) {
        query = query.eq('wine_type', wineType);
      }
      if (minPrice != null) {
        query = query.gte('price', minPrice);
      }
      if (maxPrice != null) {
        query = query.lte('price', maxPrice);
      }
      if (minRating != null) {
        query = query.gte('average_rating', minRating);
      }

      // Apply sorting and limiting
      final response = await query
          .order(sortBy, ascending: ascending)
          .limit(limit ?? 50)
          .range(offset ?? 0, (offset ?? 0) + (limit ?? 50) - 1);

      return response
          .map<WineModel>((json) => WineModel.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to fetch wines: $error');
    }
  }

  /// Get wine by ID with full details
  Future<WineModel?> getWineById(String wineId) async {
    try {
      final response = await _client
          .from('wines')
          .select('*, wineries(*)')
          .eq('id', wineId)
          .single();

      return WineModel.fromJson(response);
    } catch (error) {
      throw Exception('Failed to fetch wine details: $error');
    }
  }

  /// Get trending wines (high rated wines from last month)
  Future<List<WineModel>> getTrendingWines({int limit = 10}) async {
    try {
      final response = await _client
          .from('wines')
          .select('*, wineries(*)')
          .gte('average_rating', 4.0)
          .eq('stock_quantity', 0)
          .order('total_ratings', ascending: false)
          .order('average_rating', ascending: false)
          .limit(limit);

      return response
          .map<WineModel>((json) => WineModel.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to fetch trending wines: $error');
    }
  }

  /// Get Chilean favorite wines
  Future<List<WineModel>> getChileanFavorites({int limit = 10}) async {
    try {
      final response = await _client
          .from('wines')
          .select('*, wineries(*)')
          .eq('wineries.country', 'Chile')
          .gte('average_rating', 4.2)
          .eq('stock_quantity', 0)
          .order('average_rating', ascending: false)
          .limit(limit);

      return response
          .map<WineModel>((json) => WineModel.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to fetch Chilean favorites: $error');
    }
  }

  /// Get recommended wines for user
  Future<List<WineModel>> getRecommendedWines(String userId,
      {int limit = 10}) async {
    try {
      // Get user preferences first
      final userProfile = await _client
          .from('user_profiles')
          .select('wine_preferences')
          .eq('id', userId)
          .single();

      final preferences =
          List<String>.from(userProfile['wine_preferences'] ?? []);

      var query = _client
          .from('wines')
          .select('*, wineries(*)')
          .eq('stock_quantity', 0)
          .gte('average_rating', 3.5);

      // If user has preferences, filter by them
      if (preferences.isNotEmpty) {
        query = query.inFilter('wine_type', preferences);
      }

      final response =
          await query.order('average_rating', ascending: false).limit(limit);

      return response
          .map<WineModel>((json) => WineModel.fromJson(json))
          .toList();
    } catch (error) {
      // Fallback to general high-rated wines if user preferences fail
      return getTrendingWines(limit: limit);
    }
  }

  /// Search wines by name, winery, or region
  Future<List<WineModel>> searchWines(String query, {int limit = 50}) async {
    try {
      final response = await _client
          .from('wines')
          .select('*, wineries(*)')
          .or('name.ilike.%$query%,wineries.name.ilike.%$query%,wineries.region.ilike.%$query%')
          .eq('stock_quantity', 0)
          .order('average_rating', ascending: false)
          .limit(limit);

      return response
          .map<WineModel>((json) => WineModel.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to search wines: $error');
    }
  }

  /// Get wines for food pairing
  Future<List<WineModel>> getWinesForPairing(String foodType,
      {int limit = 10}) async {
    try {
      final response = await _client
          .from('wines')
          .select('*, wineries(*)')
          .contains('food_pairings', [foodType])
          .eq('stock_quantity', 0)
          .order('average_rating', ascending: false)
          .limit(limit);

      return response
          .map<WineModel>((json) => WineModel.fromJson(json))
          .toList();
    } catch (error) {
      throw Exception('Failed to fetch wines for pairing: $error');
    }
  }

  /// Rate a wine
  Future<void> rateWine(
    String userId,
    String wineId,
    double rating, {
    String? reviewText,
    String context = 'tasting',
  }) async {
    try {
      await _client.from('wine_ratings').upsert({
        'user_id': userId,
        'wine_id': wineId,
        'rating': rating,
        'review_text': reviewText,
        'context': context,
      });
    } catch (error) {
      throw Exception('Failed to rate wine: $error');
    }
  }

  /// Add wine to favorites
  Future<void> addToFavorites(String userId, String wineId) async {
    try {
      await _client.from('wine_favorites').upsert({
        'user_id': userId,
        'wine_id': wineId,
      });
    } catch (error) {
      throw Exception('Failed to add wine to favorites: $error');
    }
  }

  /// Remove wine from favorites
  Future<void> removeFromFavorites(String userId, String wineId) async {
    try {
      await _client
          .from('wine_favorites')
          .delete()
          .eq('user_id', userId)
          .eq('wine_id', wineId);
    } catch (error) {
      throw Exception('Failed to remove wine from favorites: $error');
    }
  }

  /// Check if wine is in user's favorites
  Future<bool> isWineFavorite(String userId, String wineId) async {
    try {
      final response = await _client
          .from('wine_favorites')
          .select('id')
          .eq('user_id', userId)
          .eq('wine_id', wineId)
          .maybeSingle();

      return response != null;
    } catch (error) {
      return false;
    }
  }

  /// Get user's favorite wines
  Future<List<WineModel>> getUserFavorites(String userId) async {
    try {
      final response = await _client
          .from('wine_favorites')
          .select('wines(*, wineries(*))')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return response
          .map<WineModel>((json) => WineModel.fromJson(json['wines']))
          .toList();
    } catch (error) {
      throw Exception('Failed to fetch user favorites: $error');
    }
  }

  /// Save search query to history
  Future<void> saveSearchHistory(String userId, String searchQuery,
      {Map<String, dynamic>? filters}) async {
    try {
      await _client.from('wine_search_history').insert({
        'user_id': userId,
        'search_query': searchQuery,
        'search_filters': filters,
      });
    } catch (error) {
      // Search history is not critical, so we can fail silently
    }
  }

  /// Get user's recent searches
  Future<List<String>> getRecentSearches(String userId,
      {int limit = 10}) async {
    try {
      final response = await _client
          .from('wine_search_history')
          .select('search_query')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);

      return response
          .map<String>((json) => json['search_query'] as String)
          .toSet() // Remove duplicates
          .toList();
    } catch (error) {
      return [];
    }
  }

  /// Get wine statistics for admin
  Future<Map<String, dynamic>> getWineStatistics() async {
    try {
      final totalWines = await _client.from('wines').select('id').count();

      final inStockWines = await _client
          .from('wines')
          .select('id')
          .gt('stock_quantity', 0)
          .count();

      final avgRating = await _client
          .from('wines')
          .select('average_rating')
          .gt('total_ratings', 0);

      double overallAvgRating = 0.0;
      if (avgRating.isNotEmpty) {
        final ratings = avgRating
            .map<double>((json) => (json['average_rating'] as num).toDouble())
            .where((rating) => rating > 0)
            .toList();

        if (ratings.isNotEmpty) {
          overallAvgRating = ratings.reduce((a, b) => a + b) / ratings.length;
        }
      }

      return {
        'total_wines': totalWines.count,
        'in_stock_wines': inStockWines.count,
        'out_of_stock_wines':
            (totalWines.count ?? 0) - (inStockWines.count ?? 0),
        'overall_avg_rating': overallAvgRating,
      };
    } catch (error) {
      throw Exception('Failed to fetch wine statistics: $error');
    }
  }
}
