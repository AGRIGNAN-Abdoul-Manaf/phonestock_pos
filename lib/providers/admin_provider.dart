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
      final response = await _apiService.get('/dashboard/stats');
      
      // ✅ Vérifier que la réponse est un Map
      if (response is Map<String, dynamic>) {
        print('📊 [AdminProvider] Dashboard stats response status: ${response['status'] ?? response['success']}');
        
        // ✅ Essayer différentes structures de réponse
        if (response.containsKey('data')) {
          _stats = response['data'] is Map ? response['data'] : response;
        } else if (response.containsKey('stats')) {
          _stats = response['stats'] is Map ? response['stats'] : response;
        } else {
          _stats = response;
        }
        _error = null;
      } else {
        print('❌ [AdminProvider] Response is not a Map: $response');
        _stats = null;
        _error = 'Réponse inattendue du serveur';
      }
    } catch (e) {
      print('❌ [AdminProvider] loadDashboardStats error: $e');
      _error = e.toString();
      _stats = null;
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
      final response = await _apiService.get('/dashboard/recent-activities');
      
      print('📊 [AdminProvider] Activities response: ${response.runtimeType}');

      // Récupérer les activités de manière sécurisée
      List<Map<String, dynamic>> activities = [];

      // Cas: la réponse est directement une liste
      if (response is List) {
        for (final item in (response as List)) {
          if (item is Map) activities.add(Map<String, dynamic>.from(item));
        }
      }

      // Cas: la réponse est un Map
      else if (response is Map<String, dynamic>) {
        // Structure 1: { "data": { "activities": [...] } } ou { "data": [...] }
        if (response.containsKey('data')) {
          final data = response['data'];
          if (data is Map && data.containsKey('activities')) {
            final activitiesData = data['activities'];
            if (activitiesData is List) {
              for (final item in activitiesData) {
                if (item is Map) activities.add(Map<String, dynamic>.from(item));
              }
            }
          } else if (data is List) {
            for (final item in data) {
              if (item is Map) activities.add(Map<String, dynamic>.from(item));
            }
          }
        }
        // Structure 2: { "activities": [...] }
        else if (response.containsKey('activities')) {
          final activitiesData = response['activities'];
          if (activitiesData is List) {
            for (final item in activitiesData) {
              if (item is Map) activities.add(Map<String, dynamic>.from(item));
            }
          }
        }
        // Structure 4: { "success": true, "data": [...] }
        else if (response.containsKey('success') && response['success'] == true) {
          if (response.containsKey('data')) {
            final data = response['data'];
            if (data is List) {
              for (final item in data) {
                if (item is Map) activities.add(Map<String, dynamic>.from(item));
              }
            }
          }
        }
      }
      
      _recentActivities = activities;
      _error = null;
      print('✅ [AdminProvider] ${activities.length} activités chargées');
    } catch (e) {
      print('❌ [AdminProvider] loadRecentActivities error: $e');
      _error = e.toString();
      _recentActivities = [];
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

  // ✅ Méthode pour obtenir une activité par type
  List<Map<String, dynamic>> getActivitiesByType(String type) {
    return _recentActivities.where((activity) => 
      activity['type'] == type
    ).toList();
  }

  // ✅ Méthode pour obtenir les 5 dernières activités
  List<Map<String, dynamic>> getRecentActivities(int count) {
    final list = List<Map<String, dynamic>>.from(_recentActivities);
    return list.take(count).toList();
  }

  // ✅ Vérifier s'il y a des activités
  bool get hasActivities => _recentActivities.isNotEmpty;

  // ✅ Réinitialiser les données
  void reset() {
    _stats = null;
    _recentActivities = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  // ✅ Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }
}