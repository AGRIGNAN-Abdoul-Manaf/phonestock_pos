import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  Map<String, dynamic>? _salesData;
  List<Map<String, dynamic>>? _topProducts;
  Map<String, dynamic>? _customerData;
  double? _totalRevenue;
  bool _isLoading = false;
  String? _error;

  // Getters
  Map<String, dynamic>? get salesData => _salesData;
  List<Map<String, dynamic>>? get topProducts => _topProducts;
  Map<String, dynamic>? get customerData => _customerData;
  double? get totalRevenue => _totalRevenue;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger le dashboard analytique
  Future<void> loadDashboard({String period = 'month'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('analytics/dashboard?period=$period');
      
      if (response.containsKey('data')) {
        final data = response['data'];
        _salesData = data['sales'];
        _topProducts = List<Map<String, dynamic>>.from(data['top_products'] ?? []);
        _customerData = data['customers'];
        _totalRevenue = (data['total_revenue'] ?? 0).toDouble();
        _error = null;
      } else {
        _error = 'Erreur lors du chargement des données analytiques';
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger les données de ventes
  Future<void> loadSalesData({String period = 'month'}) async {
    try {
      final response = await _apiService.get('analytics/sales-charts?period=$period');
      
      if (response.containsKey('data')) {
        _salesData = response['data'];
        _totalRevenue = (response['data']?['total_revenue'] ?? 0).toDouble();
        _error = null;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
    } finally {
      notifyListeners();
    }
  }

  // Charger les meilleurs produits
  Future<void> loadTopProducts({String period = 'month'}) async {
    try {
      final response = await _apiService.get('analytics/top-products?period=$period');
      
      if (response.containsKey('data')) {
        _topProducts = List<Map<String, dynamic>>.from(response['data'] ?? []);
        _error = null;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
    } finally {
      notifyListeners();
    }
  }

  // Charger les données clients
  Future<void> loadCustomerData({String period = 'month'}) async {
    try {
      final response = await _apiService.get('analytics/customer-retention?period=$period');
      
      if (response.containsKey('data')) {
        _customerData = response['data'];
        _error = null;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
    } finally {
      notifyListeners();
    }
  }

  // Réinitialiser
  void reset() {
    _salesData = null;
    _topProducts = null;
    _customerData = null;
    _totalRevenue = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}