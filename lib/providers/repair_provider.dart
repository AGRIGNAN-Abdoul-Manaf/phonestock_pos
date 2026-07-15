import 'package:flutter/material.dart';
import '../models/repair.dart';
import '../services/repair_service.dart';

class RepairProvider extends ChangeNotifier {
  final RepairService _repairService = RepairService();
  
  List<Repair> _repairs = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  String _statusFilter = '';
  RepairStats? _stats;

  List<Repair> get repairs => _repairs;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  RepairStats? get stats => _stats;

  // Charger les réparations
  Future<void> loadRepairs({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _repairs.clear();
      _hasMore = true;
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _repairService.getRepairs(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        status: _statusFilter.isNotEmpty ? _statusFilter : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final repairs = (data['data'] as List).map((e) => Repair.fromJson(e)).toList();
      
      if (refresh) {
        _repairs = repairs;
      } else {
        _repairs.addAll(repairs);
      }
      
      _currentPage = data['current_page'] ?? 1;
      _totalPages = data['last_page'] ?? 1;
      _hasMore = _currentPage < _totalPages;
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger plus
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;
    
    _isLoadingMore = true;
    notifyListeners();

    try {
      _currentPage++;
      final response = await _repairService.getRepairs(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        status: _statusFilter.isNotEmpty ? _statusFilter : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final repairs = (data['data'] as List).map((e) => Repair.fromJson(e)).toList();
      
      _repairs.addAll(repairs);
      _currentPage = data['current_page'] ?? 1;
      _totalPages = data['last_page'] ?? 1;
      _hasMore = _currentPage < _totalPages;
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Charger les statistiques
  Future<void> loadStats() async {
    try {
      _stats = await _repairService.getStats();
      notifyListeners();
    } catch (e) {
      print('❌ [Repairs] Erreur stats: $e');
    }
  }

  // Créer une réparation
  Future<bool> createRepair(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final repair = await _repairService.createRepair(data);
      _repairs.insert(0, repair);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mettre à jour une réparation
  Future<bool> updateRepair(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final repair = await _repairService.updateRepair(id, data);
      final index = _repairs.indexWhere((r) => r.id == id);
      if (index != -1) {
        _repairs[index] = repair;
      }
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mettre à jour le statut
  Future<bool> updateStatus(int id, String status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final repair = await _repairService.updateStatus(id, status);
      final index = _repairs.indexWhere((r) => r.id == id);
      if (index != -1) {
        _repairs[index] = repair;
      }
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Assigner un technicien
  Future<bool> assignTechnician(int id, int technicianId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final repair = await _repairService.assignTechnician(id, technicianId);
      final index = _repairs.indexWhere((r) => r.id == id);
      if (index != -1) {
        _repairs[index] = repair;
      }
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Supprimer une réparation
  Future<bool> deleteRepair(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repairService.deleteRepair(id);
      _repairs.removeWhere((r) => r.id == id);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Rechercher
  Future<List<Repair>> searchRepairs(String query) async {
    try {
      return await _repairService.searchRepairs(query);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // Par statut
  Future<List<Repair>> getByStatus(String status) async {
    try {
      return await _repairService.getByStatus(status);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // Filtres
  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    _repairs.clear();
    _hasMore = true;
    loadRepairs(refresh: true);
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    _currentPage = 1;
    _repairs.clear();
    _hasMore = true;
    loadRepairs(refresh: true);
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = '';
    _currentPage = 1;
    _repairs.clear();
    _hasMore = true;
    loadRepairs(refresh: true);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}