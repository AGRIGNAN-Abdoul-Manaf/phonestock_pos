import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/category.dart';
import '../services/product_service.dart';
import 'dart:convert'; // ✅ AJOUTÉ pour jsonEncode

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();
  
  // État
  List<Product> _products = [];
  List<Category> _categories = [];
  List<Brand> _brands = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  ProductFilters _filters = ProductFilters();
  
  Product? _selectedProduct;

  // Getters
  List<Product> get products => _products;
  List<Category> get categories => _categories;
  List<Brand> get brands => _brands;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  ProductFilters get filters => _filters;
  Product? get selectedProduct => _selectedProduct;
  int get totalCount => _products.length;

  Future<void> loadProductDetails(int productId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final product = await _productService.getProductById(productId);
      _selectedProduct = product;
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger les produits
  Future<void> loadProducts({bool refresh = false}) async {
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
      _filters.perPage = 15;
      final response = await _productService.getProducts(_filters);
      
      if (refresh) {
        _products = response.data;
      } else {
        _products.addAll(response.data);
      }
      
      _currentPage = response.currentPage;
      _totalPages = response.lastPage;
      _hasMore = _currentPage < _totalPages;
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger plus de produits
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;
    
    _isLoadingMore = true;
    notifyListeners();

    try {
      _currentPage++;
      _filters.perPage = 15;
      final response = await _productService.getProducts(_filters);
      
      _products.addAll(response.data);
      _currentPage = response.currentPage;
      _totalPages = response.lastPage;
      _hasMore = _currentPage < _totalPages;
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Charger les catégories
  Future<void> loadCategories() async {
    try {
      _categories = await _productService.getCategories();
      notifyListeners();
    } catch (e) {
      debugPrint('Erreur chargement catégories: $e');
    }
  }

  // Charger les marques
  Future<void> loadBrands() async {
    try {
      _brands = await _productService.getBrands();
      notifyListeners();
    } catch (e) {
      debugPrint('Erreur chargement marques: $e');
    }
  }

  // Charger toutes les données
  Future<void> loadAllData() async {
    await Future.wait([
      loadProducts(refresh: true),
      loadCategories(),
      loadBrands(),
    ]);
  }

  // ✅ CRÉER UN PRODUIT - CORRIGÉ AVEC LOGS
  Future<bool> createProduct(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 🔍 LOG : Voir ce qui est envoyé
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('📤 CRÉATION PRODUIT - DONNÉES ENVOYÉES:');
      data.forEach((key, value) {
        debugPrint('   $key: $value (${value.runtimeType})');
      });
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      final product = await _productService.createProduct(data);
      _products.insert(0, product);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ Erreur createProduct: $_error');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mettre à jour un produit
  Future<bool> updateProduct(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('📤 MISE À JOUR PRODUIT ID $id');
      data.forEach((key, value) {
        debugPrint('   $key: $value (${value.runtimeType})');
      });

      final product = await _productService.updateProduct(id, data);
      final index = _products.indexWhere((p) => p.id == id);
      if (index != -1) {
        _products[index] = product;
      }
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ Erreur updateProduct: $_error');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Supprimer un produit
  Future<bool> deleteProduct(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _productService.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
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

  // Mettre à jour le stock
  Future<bool> updateStock(int id, int quantity, String type, {String? notes}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _productService.updateStock(id, quantity, type, notes: notes);
      
      final index = _products.indexWhere((p) => p.id == id);
      if (index != -1) {
        final product = _products[index];
        final newStock = result['data']['new_quantity'] ?? product.stockQuantity;
        _products[index] = Product(
          id: product.id,
          name: product.name,
          sku: product.sku,
          barcode: product.barcode,
          description: product.description,
          categoryId: product.categoryId,
          brandId: product.brandId,
          purchasePrice: product.purchasePrice,
          sellingPrice: product.sellingPrice,
          taxRate: product.taxRate,
          stockQuantity: newStock,
          minStockAlert: product.minStockAlert,
          image: product.image,
          images: product.images,
          specifications: product.specifications,
          isActive: product.isActive,
          categoryName: product.categoryName,
          brandName: product.brandName,
          createdAt: product.createdAt,
          updatedAt: product.updatedAt,
        );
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

  // Rechercher des produits
  Future<List<Product>> searchProducts(String query) async {
    try {
      return await _productService.searchProducts(query);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // Appliquer des filtres
  void setFilters(ProductFilters filters) {
    _filters = filters;
    _currentPage = 1;
    _products.clear();
    _hasMore = true;
    loadProducts(refresh: true);
  }

  // Réinitialiser les filtres
  void clearFilters() {
    _filters = ProductFilters();
    _currentPage = 1;
    _products.clear();
    _hasMore = true;
    loadProducts(refresh: true);
  }

  // Vider l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }
}