import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/sale_service.dart';

class SaleProvider extends ChangeNotifier {
  final SaleService _saleService = SaleService();
  
  List<CartItem> _cartItems = [];
  bool _isLoading = false;
  bool _isProcessing = false;
  String? _error;
  double _discount = 0;
  String _paymentMethod = 'cash';
  int? _customerId;
  String? _notes;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  bool get isProcessing => _isProcessing;
  String? get error => _error;
  double get discount => _discount;
  String get paymentMethod => _paymentMethod;
  int? get customerId => _customerId;
  String? get notes => _notes;

  // Calculs
  double get subtotal {
    return _cartItems.fold(0, (sum, item) => sum + item.subtotal);
  }

  double get taxTotal {
    return _cartItems.fold(0, (sum, item) => sum + item.taxAmount);
  }

  double get discountTotal {
    return _cartItems.fold(0, (sum, item) => sum + item.discountAmount);
  }

  double get total {
    final total = subtotal - discountTotal + taxTotal;
    return total - (total * (_discount / 100));
  }

  int get itemCount => _cartItems.length;

  // Ajouter un produit au panier
  void addToCart(Product product, {int quantity = 1}) {
    final existingIndex = _cartItems.indexWhere(
      (item) => item.product.id == product.id
    );

    if (existingIndex != -1) {
      _cartItems[existingIndex] = _cartItems[existingIndex].copyWith(
        quantity: _cartItems[existingIndex].quantity + quantity
      );
    } else {
      _cartItems.add(CartItem(product: product, quantity: quantity));
    }
    
    notifyListeners();
  }

  // Supprimer un article du panier
  void removeFromCart(int productId) {
    _cartItems.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  // Mettre à jour la quantité
  void updateQuantity(int productId, int quantity) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (quantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index] = _cartItems[index].copyWith(quantity: quantity);
      }
      notifyListeners();
    }
  }

  // Mettre à jour la remise d'un article
  void updateItemDiscount(int productId, double discount) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      _cartItems[index] = _cartItems[index].copyWith(discount: discount);
      notifyListeners();
    }
  }

  // Vider le panier
  void clearCart() {
    _cartItems.clear();
    _discount = 0;
    _customerId = null;
    _notes = null;
    notifyListeners();
  }

  // Mettre à jour la remise globale
  void setDiscount(double discount) {
    _discount = discount;
    notifyListeners();
  }

  // Mettre à jour le mode de paiement
  void setPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  // Mettre à jour le client
  void setCustomer(int? customerId) {
    _customerId = customerId;
    notifyListeners();
  }

  // Mettre à jour les notes
  void setNotes(String notes) {
    _notes = notes;
    notifyListeners();
  }

  // Valider la vente
  Future<bool> validateSale() async {
    if (_cartItems.isEmpty) {
      _error = 'Le panier est vide';
      notifyListeners();
      return false;
    }

    _isProcessing = true;
    _error = null;
    notifyListeners();

    try {
      final items = _cartItems.map((item) => item.toJson()).toList();
      
      final result = await _saleService.createSale(
        customerId: _customerId,
        items: items,
        paymentMethod: _paymentMethod,
        discount: _discount,
        notes: _notes,
      );
      
      if (result['success'] == true) {
        _isProcessing = false;
        notifyListeners();
        return true;
      } else {
        _error = result['message'] ?? 'Erreur lors de la validation';
        _isProcessing = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isProcessing = false;
      notifyListeners();
      return false;
    }
  }

  // Scanner un code-barres
  Future<Product?> scanBarcode(String barcode) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final product = await _saleService.scanBarcode(barcode);
      
      _isLoading = false;
      notifyListeners();
      return product;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Rechercher des produits
  Future<List<Product>> searchProducts(String query) async {
    try {
      return await _saleService.searchProducts(query);
    } catch (e) {
      return [];
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}