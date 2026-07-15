import 'package:flutter/material.dart';
import '../models/warranty.dart';
import '../services/warranty_service.dart';

class WarrantyProvider extends ChangeNotifier {
  final WarrantyService _warrantyService = WarrantyService();
  
  List<Warranty> _warranties = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  String _statusFilter = '';
  WarrantyStats? _stats;
  List<Warranty> _activeWarranties = [];
  List<Warranty> _expiringSoonWarranties = [];

  List<Warranty> get warranties => _warranties;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  WarrantyStats? get stats => _stats;
  List<Warranty> get activeWarranties => _activeWarranties;
  List<Warranty> get expiringSoonWarranties => _expiringSoonWarranties;

  // Charger les garanties
  Future<void> loadWarranties({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _warranties.clear();
      _hasMore = true;
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _warrantyService.getWarranties(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        status: _statusFilter.isNotEmpty ? _statusFilter : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final warranties = (data['data'] as List).map((e) => Warranty.fromJson(e)).toList();
      
      if (refresh) {
        _warranties = warranties;
      } else {
        _warranties.addAll(warranties);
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
      final response = await _warrantyService.getWarranties(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        status: _statusFilter.isNotEmpty ? _statusFilter : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final warranties = (data['data'] as List).map((e) => Warranty.fromJson(e)).toList();
      
      _warranties.addAll(warranties);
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
      _stats = await _warrantyService.getStats();
      notifyListeners();
    } catch (e) {
      print('❌ [Warranties] Erreur stats: $e');
    }
  }

  // Charger les garanties actives
  Future<void> loadActive() async {
    try {
      _activeWarranties = await _warrantyService.getActive();
      notifyListeners();
    } catch (e) {
      print('❌ [Warranties] Erreur active: $e');
    }
  }

  // Charger les garanties proches expiration
  Future<void> loadExpiringSoon() async {
    try {
      _expiringSoonWarranties = await _warrantyService.getExpiringSoon();
      notifyListeners();
    } catch (e) {
      print('❌ [Warranties] Erreur expiring soon: $e');
    }
  }

  // Créer une garantie
  Future<bool> createWarranty(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final warranty = await _warrantyService.createWarranty(data);
      _warranties.insert(0, warranty);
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

  // Mettre à jour une garantie
  Future<bool> updateWarranty(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final warranty = await _warrantyService.updateWarranty(id, data);
      final index = _warranties.indexWhere((w) => w.id == id);
      if (index != -1) {
        _warranties[index] = warranty;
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

  // Supprimer une garantie
  Future<bool> deleteWarranty(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _warrantyService.deleteWarranty(id);
      _warranties.removeWhere((w) => w.id == id);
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

  // Réclamer une garantie
  Future<bool> claimWarranty(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final warranty = await _warrantyService.claimWarranty(id);
      final index = _warranties.indexWhere((w) => w.id == id);
      if (index != -1) {
        _warranties[index] = warranty;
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

  // Filtres
  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    _warranties.clear();
    _hasMore = true;
    loadWarranties(refresh: true);
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    _currentPage = 1;
    _warranties.clear();
    _hasMore = true;
    loadWarranties(refresh: true);
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = '';
    _currentPage = 1;
    _warranties.clear();
    _hasMore = true;
    loadWarranties(refresh: true);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}