import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/api_service.dart';
import '../models/user.dart';

class AdminProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  Map<String, dynamic>? _stats;
  List<Map<String, dynamic>> _recentActivities = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  Map<String, dynamic>? get stats => _stats;
  List<Map<String, dynamic>> get recentActivities => _recentActivities;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger les statistiques du dashboard
  Future<void> loadDashboardStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/admin/dashboard/stats');

      // ApiService returns a decoded Map<String, dynamic>. Handle accordingly.
      if (response is Map<String, dynamic>) {
        final status = response['statusCode'] ?? response['status'] ?? 200;
        if (status == 200) {
          _stats = response['data'] ?? response;
          _error = null;
        } else {
          _error = response['message'] ?? 'Erreur lors du chargement des statistiques';
        }
      } else {
        _error = 'Réponse inattendue du serveur';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger les activités récentes
  Future<void> loadRecentActivities() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/admin/dashboard/activities');

      if (response is Map<String, dynamic>) {
        final status = response['statusCode'] ?? response['status'] ?? 200;
        if (status == 200) {
          final data = response['data'] ?? response;
          _recentActivities = List<Map<String, dynamic>>.from(data['activities'] ?? []);
          _error = null;
        } else {
          _error = response['message'] ?? 'Erreur lors du chargement des activités';
        }
      } else {
        _error = 'Réponse inattendue du serveur';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger toutes les données
  Future<void> loadAllData() async {
    await loadDashboardStats();
    await loadRecentActivities();
  }

  // Réinitialiser les données
  void reset() {
    _stats = null;
    _recentActivities = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}