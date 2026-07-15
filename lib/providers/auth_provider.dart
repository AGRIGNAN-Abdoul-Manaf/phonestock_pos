import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;

  // Vérifier l'authentification au démarrage
  Future<void> checkAuth() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔍 [Auth] Vérification de l\'authentification...');
      final isAuth = await _apiService.isAuthenticated();
      
      if (isAuth) {
        print('✅ [Auth] Token trouvé');
        final userData = await _apiService.getUser();
        if (userData != null) {
          _user = User.fromJson(userData);
          print('✅ [Auth] Utilisateur chargé: ${_user?.name}');
        } else {
          // Récupérer depuis l'API
          final response = await _apiService.getProfile();
          if (response['success'] == true && response['data'] != null) {
            _user = User.fromJson(response['data']['user']);
            await _apiService.saveUser(response['data']['user']);
            print('✅ [Auth] Utilisateur récupéré depuis API: ${_user?.name}');
          }
        }
      } else {
        print('ℹ️ [Auth] Aucune session active');
      }
    } catch (e) {
      _error = e.toString();
      print('❌ [Auth] Erreur: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Inscription
  Future<bool> register({
    required String name,
    required String storeName,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
    required bool terms,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📝 [Auth] === DONNÉES D\'INSCRIPTION ===');
      print('📝 [Auth] name: "$name"');
      print('📝 [Auth] store_name: "$storeName"');
      print('📝 [Auth] phone: "$phone"');
      print('📝 [Auth] email: "$email"');
      print('📝 [Auth] password: [MASKED] (longueur: ${password.length})');
      print('📝 [Auth] password_confirmation: [MASKED] (longueur: ${passwordConfirmation.length})');
      print('📝 [Auth] terms: $terms');
      print('📝 [Auth] ===============================');

      final data = {
        'name': name,
        'store_name': storeName,
        'phone': phone,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'terms': terms,
      };
      
      print('📤 [Auth] Data envoyée: $data');

      final response = await _apiService.register(data);
      
      if (response['success'] == true) {
        print('✅ [Auth] Inscription réussie');
        if (response['data']['user'] != null) {
          _user = User.fromJson(response['data']['user']);
          print('✅ [Auth] Utilisateur: ${_user?.name}');
        }
        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de l\'inscription';
        print('❌ [Auth] Erreur: $_error');
        
        // ✅ Afficher les détails des erreurs
        if (response['errors'] != null) {
          print('❌ [Auth] Erreurs détaillées:');
          final errors = response['errors'] as Map;
          errors.forEach((key, value) {
            print('  - $key: $value');
          });
        }
        
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      print('❌ [Auth] Exception: $_error');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Connexion
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔑 [Auth] Tentative de connexion pour: $email');
      
      final response = await _apiService.login(email, password);
      
      if (response['success'] == true) {
        print('✅ [Auth] Connexion réussie');
        if (response['data']['user'] != null) {
          _user = User.fromJson(response['data']['user']);
          print('✅ [Auth] Utilisateur: ${_user?.name}');
          print('✅ [Auth] Rôle: ${_user?.role}');
        }
        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de la connexion';
        print('❌ [Auth] Erreur: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      print('❌ [Auth] Exception: $_error');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Déconnexion
  Future<void> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🚪 [Auth] Déconnexion...');
      await _apiService.logout();
      _user = null;
      _error = null;
      print('✅ [Auth] Déconnexion réussie');
    } catch (e) {
      _error = e.toString();
      print('❌ [Auth] Erreur: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Effacer les erreurs
  void clearError() {
    _error = null;
    notifyListeners();
  }
}