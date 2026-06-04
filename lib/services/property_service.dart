import '../config/api_config.dart';
import '../models/property.dart';
import 'api_service.dart';

class PropertyService {
  final ApiService _api = ApiService();

  Future<List<Property>> getProperties({Map<String, String>? filters}) async {
    final res = await _api.get(ApiConfig.properties, query: filters);
    final list = res['properties'] ?? res['data'] ?? res;
    return (list as List).map((e) => Property.fromJson(e)).toList();
  }

  Future<Property> getProperty(int id) async {
    final res = await _api.get('${ApiConfig.properties}/$id');
    return Property.fromJson(res['property'] ?? res);
  }

  Future<Property> createProperty(Map<String, dynamic> data) async {
    final res = await _api.post(ApiConfig.properties, body: data);
    return Property.fromJson(res['property'] ?? res);
  }

  Future<Property> updateProperty(int id, Map<String, dynamic> data) async {
    final res = await _api.put('${ApiConfig.properties}/$id', body: data);
    return Property.fromJson(res['property'] ?? res);
  }

  Future<void> deleteProperty(int id) async {
    await _api.delete('${ApiConfig.properties}/$id');
  }

  Future<List<Property>> search(String query) async {
    return getProperties(filters: {'search': query});
  }

  Future<List<Property>> getMyProperties() async {
    return getProperties(filters: {'mine': 'true'});
  }
}
