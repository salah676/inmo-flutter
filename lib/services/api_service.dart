import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  String? _token;

  Future<String?> get token async {
    _token ??= await _storage.read(key: 'auth_token');
    return _token;
  }

  Future<void> setToken(String? t) async {
    _token = t;
    if (t != null) {
      await _storage.write(key: 'auth_token', value: t);
    } else {
      await _storage.delete(key: 'auth_token');
    }
  }

  Future<Map<String, String>> get _headers async {
    final t = await token;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (t != null) 'Authorization': 'Bearer $t',
    };
  }

  Future<Map<String, String>> get _authHeaders async {
    final t = await token;
    return {
      if (t != null) 'Authorization': 'Bearer $t',
    };
  }

  Future<dynamic> get(String url, {Map<String, String>? query}) async {
    final uri = Uri.parse(url).replace(queryParameters: query);
    final res = await http.get(uri, headers: await _headers);
    return _handle(res);
  }

  Future<dynamic> post(String url, {Map<String, dynamic>? body}) async {
    final res = await http.post(
      Uri.parse(url),
      headers: await _headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(res);
  }

  Future<dynamic> put(String url, {Map<String, dynamic>? body}) async {
    final res = await http.put(
      Uri.parse(url),
      headers: await _headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(res);
  }

  Future<dynamic> delete(String url) async {
    final res = await http.delete(Uri.parse(url), headers: await _headers);
    return _handle(res);
  }

  Future<dynamic> uploadFile(String url, String filePath, String fieldName) async {
    final request = http.MultipartRequest('POST', Uri.parse(url));
    request.headers.addAll(await _authHeaders);
    request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));
    final stream = await request.send();
    final res = await http.Response.fromStream(stream);
    return _handle(res);
  }

  dynamic _handle(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return {'success': true};
      return jsonDecode(res.body);
    }
    if (res.statusCode == 401) {
      setToken(null);
      throw ApiException('Sesión expirada', res.statusCode);
    }
    final body = res.body.isNotEmpty ? jsonDecode(res.body) : {};
    throw ApiException(
      body['error'] ?? body['message'] ?? 'Error de conexión',
      res.statusCode,
    );
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
