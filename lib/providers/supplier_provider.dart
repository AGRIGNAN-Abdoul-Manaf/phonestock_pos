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

  // Getters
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
      
      // ✅ Sécuriser la récupération des données
      final data = response['data'] ?? response;
      final List<dynamic> items = data['data'] is List ? data['data'] : [];
      final List<Supplier> suppliers = items.map((e) => Supplier.fromJson(e)).toList();
      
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
      print('❌ [SupplierProvider] loadSuppliers error: $e');
      _error = 'Erreur lors du chargement des fournisseurs: ${e.toString()}';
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
      
      final data = response['data'] ?? response;
      final List<dynamic> items = data['data'] is List ? data['data'] : [];
      final List<Supplier> suppliers = items.map((e) => Supplier.fromJson(e)).toList();
      
      _suppliers.addAll(suppliers);
      _currentPage = data['current_page'] ?? 1;
      _totalPages = data['last_page'] ?? 1;
      _hasMore = _currentPage < _totalPages;
      
      _error = null;
    } catch (e) {
      print('❌ [SupplierProvider] loadMore error: $e');
      _error = 'Erreur lors du chargement: ${e.toString()}';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Charger les statistiques
  Future<void> loadStats() async {
    try {
      _stats = await _supplierService.getStats();
      _error = null;
      notifyListeners();
    } catch (e) {
      print('❌ [SupplierProvider] loadStats error: $e');
      // Ne pas afficher d'erreur pour les stats
    }
  }

  // ✅ Créer un fournisseur avec logs de débogage
  Future<bool> createSupplier(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📤 [SupplierProvider] Création fournisseur avec: $data');
      final supplier = await _supplierService.createSupplier(data);
      _suppliers.insert(0, supplier);
      _error = null;
      await loadStats();
      notifyListeners();
      print('✅ [SupplierProvider] Fournisseur créé avec succès');
      return true;
    } catch (e) {
      print('❌ [SupplierProvider] Erreur création: $e');
      _error = 'Erreur lors de la création: ${e.toString()}';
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
      await loadStats();
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [SupplierProvider] Erreur mise à jour: $e');
      _error = 'Erreur lors de la mise à jour: ${e.toString()}';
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
      await loadStats();
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [SupplierProvider] Erreur suppression: $e');
      _error = 'Erreur lors de la suppression: ${e.toString()}';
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
      await loadStats();
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [SupplierProvider] Erreur toggle status: $e');
      _error = 'Erreur lors du changement de statut: ${e.toString()}';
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
      print('❌ [SupplierProvider] Erreur delivery history: $e');
      _error = e.toString();
      return {'data': []};
    }
  }

  // Rechercher
  Future<List<Supplier>> searchSuppliers(String query) async {
    try {
      return await _supplierService.searchSuppliers(query);
    } catch (e) {
      print('❌ [SupplierProvider] Erreur search: $e');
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
    if (_selectedSuppliers.length == _suppliers.length && _suppliers.isNotEmpty) {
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
      await loadStats();
      notifyListeners();
      return result;
    } catch (e) {
      print('❌ [SupplierProvider] Erreur bulk delete: $e');
      _error = 'Erreur lors de la suppression: ${e.toString()}';
      notifyListeners();
      return {'success': false, 'message': _error};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _suppliers.clear();
    _selectedSuppliers.clear();
    _isLoading = false;
    _isLoadingMore = false;
    _isSelectionMode = false;
    _error = null;
    _currentPage = 1;
    _totalPages = 1;
    _hasMore = true;
    _searchQuery = '';
    _stats = null;
    notifyListeners();
  }
}