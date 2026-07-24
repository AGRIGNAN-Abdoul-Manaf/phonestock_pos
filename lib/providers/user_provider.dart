import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<User> _users = [];
  UserStats? _stats;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _limit = 15;
  String _searchQuery = '';
  String? _error;

  // Getters
  List<User> get users => _users;
  UserStats? get stats => _stats;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;

  // Charger les utilisateurs
  Future<void> loadUsers({bool refresh = false}) async {
    if (_isLoading) return;
    
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _users = [];
    }
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        'users?page=$_currentPage&limit=$_limit&search=${Uri.encodeComponent(_searchQuery)}'
      );
      
      print('📤 [UserProvider] loadUsers response: $response');
      
      // ✅ CORRECTION : Gérer la structure paginée
      List<User> users = [];
      
      if (response is Map<String, dynamic>) {
        if (response.containsKey('data')) {
          final data = response['data'];
          if (data is Map<String, dynamic> && data.containsKey('data')) {
            // Structure paginée: { data: { data: [...] } }
            final listData = data['data'];
            if (listData is List) {
              users = (listData as List).map((json) => User.fromJson(json as Map<String, dynamic>)).toList();
            }
            _hasMore = data['current_page'] < data['last_page'];
          } else if (data is List) {
            // Structure simple: { data: [...] }
            users = (data as List).map((json) => User.fromJson(json as Map<String, dynamic>)).toList();
            _hasMore = users.length >= _limit;
          }
        } else if (response.containsKey('users')) {
          // Structure: { users: [...] }
          final data = response['users'];
          if (data is List) {
            users = (data as List).map((json) => User.fromJson(json as Map<String, dynamic>)).toList();
            _hasMore = users.length >= _limit;
          }
        }
      } else if (response is List) {
        users = (response as List).map((json) => User.fromJson(json as Map<String, dynamic>)).toList();
        _hasMore = users.length >= _limit;
      }
      
      if (refresh) {
        _users = users;
      } else {
        _users.addAll(users);
      }
      
      _error = null;
      print('✅ [UserProvider] ${users.length} utilisateurs chargés');
      
    } catch (e) {
      print('❌ [UserProvider] loadUsers error: $e');
      _error = 'Erreur de connexion: ${e.toString()}';
      _users = refresh ? [] : _users;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger plus d'utilisateurs
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    
    _isLoadingMore = true;
    _currentPage++;
    notifyListeners();
    
    await loadUsers();
    
    _isLoadingMore = false;
    notifyListeners();
  }

  // Charger les statistiques - ✅ CORRIGÉ
  Future<void> loadStats() async {
    try {
      final response = await _apiService.get('users/stats');
      
      print('📤 [UserProvider] loadStats response: $response');
      
      if (response is Map<String, dynamic>) {
        if (response.containsKey('data')) {
          final data = response['data'];
          _stats = UserStats.fromJson(data);
          _error = null;
        } else if (response.containsKey('total_users')) {
          // ✅ Si la réponse est directement les stats
          _stats = UserStats.fromJson(response);
          _error = null;
        } else {
          // ✅ Si pas de stats, créer des stats par défaut
          _stats = UserStats(
            total: _users.length,
            active: _users.where((u) => u.isActive).length,
            inactive: _users.where((u) => !u.isActive).length,
            admins: _users.where((u) => u.role == 'admin').length,
            managers: _users.where((u) => u.role == 'manager').length,
            cashiers: _users.where((u) => u.role == 'cashier').length,
            users: _users.where((u) => u.role == 'user').length,
          );
          _error = null;
        }
      } else {
        // ✅ Fallback : stats basées sur les données locales
        _stats = UserStats(
          total: _users.length,
          active: _users.where((u) => u.isActive).length,
          inactive: _users.where((u) => !u.isActive).length,
          admins: _users.where((u) => u.role == 'admin').length,
          managers: _users.where((u) => u.role == 'manager').length,
          cashiers: _users.where((u) => u.role == 'cashier').length,
          users: _users.where((u) => u.role == 'user').length,
        );
        _error = null;
      }
    } catch (e) {
      print('⚠️ [UserProvider] Stats API non disponible, utilisation des données locales');
      _stats = UserStats(
        total: _users.length,
        active: _users.where((u) => u.isActive).length,
        inactive: _users.where((u) => !u.isActive).length,
        admins: _users.where((u) => u.role == 'admin').length,
        managers: _users.where((u) => u.role == 'manager').length,
        cashiers: _users.where((u) => u.role == 'cashier').length,
        users: _users.where((u) => u.role == 'user').length,
      );
      _error = null;
    } finally {
      notifyListeners();
    }
  }

  // Rechercher des utilisateurs
  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    _hasMore = true;
    loadUsers(refresh: true);
  }

  // ✅ Créer un utilisateur
  Future<bool> createUser(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('users', data);
      
      if (response.containsKey('data')) {
        await loadUsers(refresh: true);
        await loadStats();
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

  // ✅ Mettre à jour un utilisateur
  Future<bool> updateUser(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.put('users/$id', data);
      
      if (response.containsKey('data')) {
        await loadUsers(refresh: true);
        await loadStats();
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

  // ✅ Supprimer un utilisateur
  Future<bool> deleteUser(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('users/$id');
      
      if (response.containsKey('success') && response['success'] == true) {
        await loadUsers(refresh: true);
        await loadStats();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de la suppression';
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

  // ✅ Changer le statut d'un utilisateur
  Future<bool> toggleStatus(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.patch('users/$id/toggle-status', {});
      
      if (response.containsKey('success') && response['success'] == true) {
        await loadUsers(refresh: true);
        await loadStats();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors du changement de statut';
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

  // ✅ Changer le rôle d'un utilisateur
  Future<bool> changeRole(int id, String role) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.patch('users/$id/change-role', {
        'role': role,
      });
      
      if (response.containsKey('success') && response['success'] == true) {
        await loadUsers(refresh: true);
        await loadStats();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors du changement de rôle';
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

  // ✅ Récupérer un utilisateur par ID
  Future<User?> getUserById(int id) async {
    try {
      final response = await _apiService.get('users/$id');
      
      if (response.containsKey('data')) {
        return User.fromJson(response['data']);
      } else {
        _error = response['message'] ?? 'Utilisateur non trouvé';
        return null;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return null;
    }
  }

  // ✅ Réinitialiser le mot de passe
  Future<bool> resetPassword(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('users/$id/reset-password', {});
      
      if (response.containsKey('success') && response['success'] == true) {
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de la réinitialisation';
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

  // ✅ Filtrer les utilisateurs par rôle
  Future<void> filterByRole(String role) async {
    _currentPage = 1;
    _hasMore = true;
    _users = [];
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        'users?role=$role&page=$_currentPage&limit=$_limit'
      );
      
      if (response.containsKey('data')) {
        final List<dynamic> data = response['data'] ?? [];
        _users = data
            .map((json) => User.fromJson(json as Map<String, dynamic>))
            .toList();
        _hasMore = data.length >= _limit;
        _error = null;
      } else {
        _error = 'Erreur lors du filtrage des utilisateurs';
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Exporter les utilisateurs
  Future<String?> exportUsers() async {
    try {
      final response = await _apiService.get('users/export');
      
      if (response.containsKey('data') && response['data'] != null) {
        return response['data']['file_url'];
      } else {
        _error = response['message'] ?? 'Erreur lors de l\'exportation';
        return null;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return null;
    }
  }

  // ✅ Supprimer plusieurs utilisateurs
  Future<bool> bulkDelete(List<int> ids) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('users/bulk-delete', {
        'ids': ids,
      });
      
      if (response.containsKey('success') && response['success'] == true) {
        await loadUsers(refresh: true);
        await loadStats();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de la suppression';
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

  // ✅ Réinitialiser toutes les données
  void reset() {
    _users = [];
    _stats = null;
    _isLoading = false;
    _isLoadingMore = false;
    _error = null;
    _currentPage = 1;
    _hasMore = true;
    _searchQuery = '';
    notifyListeners();
  }
}

// ✅ Statistiques des utilisateurs
class UserStats {
  final int total;
  final int active;
  final int inactive;
  final int admins;
  final int managers;
  final int cashiers;
  final int users;

  UserStats({
    required this.total,
    required this.active,
    required this.inactive,
    required this.admins,
    required this.managers,
    required this.cashiers,
    required this.users,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      total: json['total'] ?? json['total_users'] ?? 0,
      active: json['active'] ?? json['active_users'] ?? 0,
      inactive: json['inactive'] ?? json['inactive_users'] ?? 0,
      admins: json['admins'] ?? 0,
      managers: json['managers'] ?? 0,
      cashiers: json['cashiers'] ?? 0,
      users: json['users'] ?? 0,
    );
  }
}