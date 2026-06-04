import '../config/api_config.dart';
import '../models/lead.dart';
import 'api_service.dart';

class LeadService {
  final ApiService _api = ApiService();

  Future<List<Lead>> getLeads() async {
    final res = await _api.get(ApiConfig.leads);
    final list = res['leads'] ?? res['data'] ?? res;
    return (list as List).map((e) => Lead.fromJson(e)).toList();
  }

  Future<Lead> createLead({
    required int propertyId,
    required String name,
    String? email,
    String? phone,
    String? message,
  }) async {
    final res = await _api.post(ApiConfig.leads, body: {
      'property_id': propertyId,
      'name': name,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (message != null) 'message': message,
    });
    return Lead.fromJson(res['lead'] ?? res);
  }

  Future<Lead> updateLeadStatus(int id, String status) async {
    final res = await _api.put('${ApiConfig.leads}/$id', body: {
      'status': status,
    });
    return Lead.fromJson(res['lead'] ?? res);
  }
}
