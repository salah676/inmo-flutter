import 'package:flutter/material.dart';
import '../models/property.dart';
import '../services/property_service.dart';
import '../services/favorite_service.dart';

class PropertyProvider extends ChangeNotifier {
  final PropertyService _propertyService = PropertyService();
  final FavoriteService _favoriteService = FavoriteService();

  List<Property> _properties = [];
  List<Property> _myProperties = [];
  List<Property> _favorites = [];
  Property? _selectedProperty;
  bool _loading = false;
  String? _error;
  String _searchQuery = '';

  List<Property> get properties => _properties;
  List<Property> get myProperties => _myProperties;
  List<Property> get favorites => _favorites;
  Property? get selectedProperty => _selectedProperty;
  bool get loading => _loading;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  Future<void> loadProperties({Map<String, String>? filters}) async {
    _loading = true;
    notifyListeners();
    try {
      _properties = await _propertyService.getProperties(filters: filters);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadMyProperties() async {
    _loading = true;
    notifyListeners();
    try {
      _myProperties = await _propertyService.getMyProperties();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    try {
      _favorites = await _favoriteService.getFavorites();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadProperty(int id) async {
    _loading = true;
    notifyListeners();
    try {
      _selectedProperty = await _propertyService.getProperty(id);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> toggleFavorite(int propertyId) async {
    final result = await _favoriteService.toggleFavorite(propertyId);
    await loadFavorites();
    return result;
  }

  Future<void> search(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      await loadProperties();
      return;
    }
    _loading = true;
    notifyListeners();
    try {
      _properties = await _propertyService.search(query);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> deleteProperty(int id) async {
    try {
      await _propertyService.deleteProperty(id);
      _myProperties.removeWhere((p) => p.id == id);
      _properties.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
