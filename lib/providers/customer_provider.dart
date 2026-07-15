import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../services/customer_service.dart';

class CustomerProvider extends ChangeNotifier {
  final CustomerService _customerService = CustomerService();
  
  List<Customer> _customers = [];
  List<Customer> _selectedCustomers = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSelectionMode = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  CustomerStats? _stats;

  List<Customer> get customers => _customers;
  List<Customer> get selectedCustomers => _selectedCustomers;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSelectionMode => _isSelectionMode;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;
  CustomerStats? get stats => _stats;
  int get selectedCount => _selectedCustomers.length;

  // Charger les clients
  Future<void> loadCustomers({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _customers.clear();
      _hasMore = true;
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _customerService.getCustomers(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final customers = (data['data'] as List).map((e) => Customer.fromJson(e)).toList();
      
      if (refresh) {
        _customers = customers;
      } else {
        _customers.addAll(customers);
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
      final response = await _customerService.getCustomers(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final customers = (data['data'] as List).map((e) => Customer.fromJson(e)).toList();
      
      _customers.addAll(customers);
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
      _stats = await _customerService.getStats();
      notifyListeners();
    } catch (e) {
      print('❌ [Customers] Erreur stats: $e');
    }
  }

  // Créer un client
  Future<bool> createCustomer(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final customer = await _customerService.createCustomer(data);
      _customers.insert(0, customer);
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

  // Modifier un client
  Future<bool> updateCustomer(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final customer = await _customerService.updateCustomer(id, data);
      final index = _customers.indexWhere((c) => c.id == id);
      if (index != -1) {
        _customers[index] = customer;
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

  // Supprimer un client
  Future<bool> deleteCustomer(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _customerService.deleteCustomer(id);
      _customers.removeWhere((c) => c.id == id);
      _selectedCustomers.removeWhere((c) => c.id == id);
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

  // Suppression multiple
  Future<Map<String, dynamic>> bulkDelete(List<int> ids) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _customerService.bulkDelete(ids);
      _customers.removeWhere((c) => ids.contains(c.id));
      _selectedCustomers.clear();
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

  // Historique d'achats
  Future<Map<String, dynamic>> getPurchaseHistory(int customerId) async {
    try {
      return await _customerService.getPurchaseHistory(customerId);
    } catch (e) {
      _error = e.toString();
      return {};
    }
  }

  // Rechercher
  Future<List<Customer>> searchCustomers(String query) async {
    try {
      return await _customerService.searchCustomers(query);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // Meilleurs clients
  Future<List<Customer>> getTopCustomers({int limit = 10}) async {
    try {
      return await _customerService.getTopCustomers(limit: limit);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // Sélectionner un client
  void toggleSelection(Customer customer) {
    if (_selectedCustomers.contains(customer)) {
      _selectedCustomers.remove(customer);
    } else {
      _selectedCustomers.add(customer);
    }
    _isSelectionMode = _selectedCustomers.isNotEmpty;
    notifyListeners();
  }

  // Sélectionner tout
  void selectAll() {
    if (_selectedCustomers.length == _customers.length) {
      _selectedCustomers.clear();
      _isSelectionMode = false;
    } else {
      _selectedCustomers = List.from(_customers);
      _isSelectionMode = true;
    }
    notifyListeners();
  }

  // Désélectionner tout
  void clearSelection() {
    _selectedCustomers.clear();
    _isSelectionMode = false;
    notifyListeners();
  }

  // Rechercher
  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    _customers.clear();
    _hasMore = true;
    _selectedCustomers.clear();
    _isSelectionMode = false;
    loadCustomers(refresh: true);
  }

  void clearSearch() {
    _searchQuery = '';
    _currentPage = 1;
    _customers.clear();
    _hasMore = true;
    loadCustomers(refresh: true);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}