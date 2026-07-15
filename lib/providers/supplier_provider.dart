import 'package:flutter/material.dart';
import '../models/supplier.dart';
import '../services/supplier_service.dart';

class SupplierProvider extends ChangeNotifier {
  final SupplierService _supplierService = SupplierService();
  
  List<Supplier> _suppliers = [];
  List<Supplier> _selectedSuppliers = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSelectionMode = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  SupplierStats? _stats;

  List<Supplier> get suppliers => _suppliers;
  List<Supplier> get selectedSuppliers => _selectedSuppliers;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSelectionMode => _isSelectionMode;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  SupplierStats? get stats => _stats;
  int get selectedCount => _selectedSuppliers.length;

  // Charger les fournisseurs
  Future<void> loadSuppliers({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _suppliers.clear();
      _hasMore = true;
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _supplierService.getSuppliers(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final suppliers = (data['data'] as List).map((e) => Supplier.fromJson(e)).toList();
      
      if (refresh) {
        _suppliers = suppliers;
      } else {
        _suppliers.addAll(suppliers);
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
      final response = await _supplierService.getSuppliers(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final suppliers = (data['data'] as List).map((e) => Supplier.fromJson(e)).toList();
      
      _suppliers.addAll(suppliers);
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
      _stats = await _supplierService.getStats();
      notifyListeners();
    } catch (e) {
      print('❌ [Suppliers] Erreur stats: $e');
    }
  }

  // Créer un fournisseur
  Future<bool> createSupplier(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final supplier = await _supplierService.createSupplier(data);
      _suppliers.insert(0, supplier);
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

  // Modifier un fournisseur
  Future<bool> updateSupplier(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final supplier = await _supplierService.updateSupplier(id, data);
      final index = _suppliers.indexWhere((s) => s.id == id);
      if (index != -1) {
        _suppliers[index] = supplier;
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

  // Supprimer un fournisseur
  Future<bool> deleteSupplier(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _supplierService.deleteSupplier(id);
      _suppliers.removeWhere((s) => s.id == id);
      _selectedSuppliers.removeWhere((s) => s.id == id);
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

  // Toggle status
  Future<bool> toggleStatus(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final supplier = await _supplierService.toggleStatus(id);
      final index = _suppliers.indexWhere((s) => s.id == id);
      if (index != -1) {
        _suppliers[index] = supplier;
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

  // Historique des livraisons
  Future<Map<String, dynamic>> getDeliveryHistory(int supplierId) async {
    try {
      return await _supplierService.getDeliveryHistory(supplierId);
    } catch (e) {
      _error = e.toString();
      return {};
    }
  }

  // Rechercher
  Future<List<Supplier>> searchSuppliers(String query) async {
    try {
      return await _supplierService.searchSuppliers(query);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // Sélection multiple
  void toggleSelection(Supplier supplier) {
    if (_selectedSuppliers.contains(supplier)) {
      _selectedSuppliers.remove(supplier);
    } else {
      _selectedSuppliers.add(supplier);
    }
    _isSelectionMode = _selectedSuppliers.isNotEmpty;
    notifyListeners();
  }

  void selectAll() {
    if (_selectedSuppliers.length == _suppliers.length) {
      _selectedSuppliers.clear();
      _isSelectionMode = false;
    } else {
      _selectedSuppliers = List.from(_suppliers);
      _isSelectionMode = true;
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedSuppliers.clear();
    _isSelectionMode = false;
    notifyListeners();
  }

  // Filtres
  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    _suppliers.clear();
    _hasMore = true;
    _selectedSuppliers.clear();
    _isSelectionMode = false;
    loadSuppliers(refresh: true);
  }

  void clearSearch() {
    _searchQuery = '';
    _currentPage = 1;
    _suppliers.clear();
    _hasMore = true;
    loadSuppliers(refresh: true);
  }

  // Suppression multiple
  Future<Map<String, dynamic>> bulkDelete(List<int> ids) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _supplierService.bulkDelete(ids);
      _suppliers.removeWhere((s) => ids.contains(s.id));
      _selectedSuppliers.clear();
      _isSelectionMode = false;
      _error = null;
      notifyListeners();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}