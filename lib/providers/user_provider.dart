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
      
      if (response.containsKey('data')) {
        final List<dynamic> data = response['data'] ?? [];
        final List<User> newUsers = data
            .map((json) => User.fromJson(json as Map<String, dynamic>))
            .toList();
        
        if (refresh) {
          _users = newUsers;
        } else {
          _users.addAll(newUsers);
        }
        
        _hasMore = newUsers.length >= _limit;
        _error = null;
      } else {
        _error = response['message'] ?? 'Erreur lors du chargement des utilisateurs';
        _users = refresh ? [] : _users;
      }
    } catch (e) {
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

  // Charger les statistiques
  Future<void> loadStats() async {
    try {
      final response = await _apiService.get('users/stats');
      
      if (response.containsKey('data')) {
        _stats = UserStats.fromJson(response['data']);
        _error = null;
      } else {
        _stats = null;
      }
    } catch (e) {
      // Ne pas afficher d'erreur pour les stats
      _stats = null;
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
      total: json['total'] ?? 0,
      active: json['active'] ?? 0,
      inactive: json['inactive'] ?? 0,
      admins: json['admins'] ?? 0,
      managers: json['managers'] ?? 0,
      cashiers: json['cashiers'] ?? 0,
      users: json['users'] ?? 0,
    );
  }
}