import 'package:flutter/material.dart';
import '../models/stock.dart';
import '../services/stock_service.dart';

class StockProvider extends ChangeNotifier {
  final StockService _stockService = StockService();
  
  List<StockProduct> _products = [];
  List<StockMovement> _movements = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  String _stockStatus = '';
  String _searchQuery = '';
  StockStats? _stats;
  List<StockProduct> _lowStockProducts = [];
  List<StockProduct> _outOfStockProducts = [];

  List<StockProduct> get products => _products;
  List<StockMovement> get movements => _movements;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  String get stockStatus => _stockStatus;
  String get searchQuery => _searchQuery;
  StockStats? get stats => _stats;
  List<StockProduct> get lowStockProducts => _lowStockProducts;
  List<StockProduct> get outOfStockProducts => _outOfStockProducts;

  // Charger le stock
  Future<void> loadStock({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _products.clear();
      _hasMore = true;
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _stockService.getStock(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        stockStatus: _stockStatus.isNotEmpty ? _stockStatus : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final productsData = data['products'];
      final products = (productsData['data'] as List)
          .map((e) => StockProduct.fromJson(e))
          .toList();
      
      if (refresh) {
        _products = products;
      } else {
        _products.addAll(products);
      }
      
      _currentPage = productsData['current_page'] ?? 1;
      _totalPages = productsData['last_page'] ?? 1;
      _hasMore = _currentPage < _totalPages;
      
      // Mettre à jour les stats
      _stats = StockStats.fromJson(data['stats']);
      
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
      final response = await _stockService.getStock(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        stockStatus: _stockStatus.isNotEmpty ? _stockStatus : null,
        page: _currentPage,
      );
      
      final data = response['data'];
      final productsData = data['products'];
      final products = (productsData['data'] as List)
          .map((e) => StockProduct.fromJson(e))
          .toList();
      
      _products.addAll(products);
      _currentPage = productsData['current_page'] ?? 1;
      _totalPages = productsData['last_page'] ?? 1;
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
      _stats = await _stockService.getStats();
      notifyListeners();
    } catch (e) {
      print('❌ [Stock] Erreur stats: $e');
    }
  }

  // Charger les mouvements
  Future<void> loadMovements({
    int? productId,
    String? type,
    bool refresh = false,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _movements.clear();
      _hasMore = true;
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _stockService.getMovements(
        productId: productId,
        type: type,
        page: _currentPage,
      );
      
      final data = response['data'];
      final movements = (data['data'] as List)
          .map((e) => StockMovement.fromJson(e))
          .toList();
      
      if (refresh) {
        _movements = movements;
      } else {
        _movements.addAll(movements);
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

  // Charger les produits en stock faible
  Future<void> loadLowStock() async {
    try {
      _lowStockProducts = await _stockService.getLowStock();
      notifyListeners();
    } catch (e) {
      print('❌ [Stock] Erreur low stock: $e');
    }
  }

  // Charger les produits en rupture
  Future<void> loadOutOfStock() async {
    try {
      _outOfStockProducts = await _stockService.getOutOfStock();
      notifyListeners();
    } catch (e) {
      print('❌ [Stock] Erreur out of stock: $e');
    }
  }

  // Approvisionner
  Future<bool> restock({
    required int productId,
    required int quantity,
    int? supplierId,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _stockService.restock(
        productId: productId,
        quantity: quantity,
        supplierId: supplierId,
        notes: notes,
      );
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

  // Ajuster le stock
  Future<bool> adjustStock({
    required int productId,
    required int quantity,
    required String type,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _stockService.adjustStock(
        productId: productId,
        quantity: quantity,
        type: type,
        notes: notes,
      );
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

  // Filtrer
  void setStockStatus(String status) {
    _stockStatus = status;
    _currentPage = 1;
    _products.clear();
    _hasMore = true;
    loadStock(refresh: true);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    _products.clear();
    _hasMore = true;
    loadStock(refresh: true);
  }

  void clearFilters() {
    _stockStatus = '';
    _searchQuery = '';
    _currentPage = 1;
    _products.clear();
    _hasMore = true;
    loadStock(refresh: true);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}