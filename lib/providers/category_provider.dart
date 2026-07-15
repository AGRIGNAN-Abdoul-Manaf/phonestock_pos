import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/category.dart';

class CategoryProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger les catégories
  Future<void> loadCategories({bool refresh = false}) async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('categories');
      
      if (response.containsKey('data')) {
        final List data = response['data'] ?? [];
        _categories = data.map((json) => Category.fromJson(json)).toList();
        _error = null;
      } else {
        _error = 'Erreur lors du chargement des catégories';
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Créer une catégorie
  Future<bool> createCategory(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('categories', data);
      
      if (response.containsKey('data')) {
        await loadCategories(refresh: true);
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de la création';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mettre à jour une catégorie
  Future<bool> updateCategory(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.put('categories/$id', data);
      
      if (response.containsKey('data')) {
        await loadCategories(refresh: true);
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de la mise à jour';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Supprimer une catégorie
  Future<bool> deleteCategory(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.delete('categories/$id');
      await loadCategories(refresh: true);
      return true;
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Réinitialiser
  void reset() {
    _categories = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}