import '../config/api_config.dart';
import '../models/property.dart';
import 'api_service.dart';

class FavoriteService {
  final ApiService _api = ApiService();

  Future<List<Property>> getFavorites() async {
    final res = await _api.get(ApiConfig.favorites);
    final list = res['favorites'] ?? res['data'] ?? res;
    return (list as List).map((e) => Property.fromJson(e)).toList();
  }

  Future<bool> toggleFavorite(int propertyId) async {
    final res = await _api.post(ApiConfig.favorites, body: {
      'property_id': propertyId,
    });
    return res['favorited'] ?? false;
  }

  Future<bool> isFavorite(int propertyId) async {
    try {
      final res = await _api.get('${ApiConfig.favorites}/check', query: {
        'property_id': propertyId.toString(),
      });
      return res['favorited'] ?? false;
    } catch (_) {
      return false;
    }
  }
}
