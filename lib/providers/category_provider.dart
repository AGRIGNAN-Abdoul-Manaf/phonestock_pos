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
      
      print('📊 [CategoryProvider] Response: $response');
      
      // ✅ CORRECTION : Extraire correctement les données paginées
      List<Category> categories = [];
      
      if (response is Map<String, dynamic>) {
        // ✅ Structure: { "success": true, "data": { "data": [...] } }
        if (response.containsKey('data')) {
          final data = response['data'];
          
          if (data is Map<String, dynamic>) {
            // ✅ Structure paginée: data.data est la liste
            if (data.containsKey('data')) {
              final listData = data['data'];
              if (listData is List) {
                categories = listData.map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
              } else {
                print('⚠️ [CategoryProvider] listData n\'est pas une liste: ${listData.runtimeType}');
              }
            }
            // ✅ Structure alternative: data est directement la liste
            else if (data is List) {
              categories = (data as List).map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
            }
          } 
          // ✅ Structure: data est directement une liste
          else if (data is List) {
            categories = (data as List).map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
          }
        } 
        // ✅ Structure alternative: { "categories": [...] }
        else if (response.containsKey('categories')) {
          final data = response['categories'];
          if (data is List) {
            categories = (data as List).map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
          }
        }
        // ✅ Structure alternative: la réponse est directement la liste
        else if (response is List) {
          categories = (response as List).map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
        }
        else {
          print('⚠️ [CategoryProvider] Structure de réponse inconnue');
        }
      } else if (response is List) {
        categories = (response as List).map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        print('⚠️ [CategoryProvider] Response inattendue: ${response.runtimeType}');
        _error = 'Format de réponse inattendu';
      }
      
      _categories = categories;
      _error = categories.isEmpty ? 'Aucune catégorie trouvée' : null;
      
      print('✅ [CategoryProvider] ${categories.length} catégories chargées');
      
    } catch (e) {
      print('❌ [CategoryProvider] Error: $e');
      _error = 'Erreur de connexion: ${e.toString()}';
      _categories = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Créer une catégorie
  Future<bool> createCategory(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('categories', data);
      
      print('📤 [CategoryProvider] Create response: $response');
      
      if (response is Map<String, dynamic>) {
        if (response.containsKey('success') && response['success'] == true) {
          await loadCategories(refresh: true);
          return true;
        } else if (response.containsKey('data')) {
          await loadCategories(refresh: true);
          return true;
        } else {
          _error = response['message'] ?? 'Erreur lors de la création';
          return false;
        }
      } else {
        _error = 'Réponse inattendue du serveur';
        return false;
      }
    } catch (e) {
      print('❌ [CategoryProvider] createCategory error: $e');
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Mettre à jour une catégorie
  Future<bool> updateCategory(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.put('categories/$id', data);
      
      print('📤 [CategoryProvider] Update response: $response');
      
      if (response is Map<String, dynamic>) {
        if (response.containsKey('success') && response['success'] == true) {
          await loadCategories(refresh: true);
          return true;
        } else if (response.containsKey('data')) {
          await loadCategories(refresh: true);
          return true;
        } else {
          _error = response['message'] ?? 'Erreur lors de la mise à jour';
          return false;
        }
      } else {
        _error = 'Réponse inattendue du serveur';
        return false;
      }
    } catch (e) {
      print('❌ [CategoryProvider] updateCategory error: $e');
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Supprimer une catégorie
  Future<bool> deleteCategory(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('categories/$id');
      
      print('📤 [CategoryProvider] Delete response: $response');
      
      if (response is Map<String, dynamic>) {
        if (response.containsKey('success') && response['success'] == true) {
          await loadCategories(refresh: true);
          return true;
        } else if (response.containsKey('message') && response['message'] == 'Category deleted successfully') {
          await loadCategories(refresh: true);
          return true;
        } else {
          _error = response['message'] ?? 'Erreur lors de la suppression';
          return false;
        }
      } else {
        await loadCategories(refresh: true);
        return true;
      }
    } catch (e) {
      print('❌ [CategoryProvider] deleteCategory error: $e');
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Réinitialiser
  void reset() {
    _categories = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  // ✅ Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ✅ Vérifier si des catégories existent
  bool get hasCategories => _categories.isNotEmpty;

  // ✅ Obtenir une catégorie par ID
  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // ✅ Compter les catégories
  int get count => _categories.length;
}