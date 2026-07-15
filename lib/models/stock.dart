import 'package:flutter/material.dart';
import 'product.dart';

class StockProduct {
  final int id;
  final String name;
  final String sku;
  final String? barcode;
  final int stockQuantity;
  final int minStockAlert;
  final double purchasePrice;
  final double sellingPrice;
  final String? image;
  final String? categoryName;
  final String? brandName;
  final String stockStatus;

  StockProduct({
    required this.id,
    required this.name,
    required this.sku,
    this.barcode,
    required this.stockQuantity,
    required this.minStockAlert,
    required this.purchasePrice,
    required this.sellingPrice,
    this.image,
    this.categoryName,
    this.brandName,
    required this.stockStatus,
  });

  factory StockProduct.fromJson(Map<String, dynamic> json) {
    return StockProduct(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      barcode: json['barcode'],
      stockQuantity: json['stock_quantity'] ?? 0,
      minStockAlert: json['min_stock_alert'] ?? 5,
      purchasePrice: (json['purchase_price'] ?? 0).toDouble(),
      sellingPrice: (json['selling_price'] ?? 0).toDouble(),
      image: json['image'],
      categoryName: json['category']?['name'],
      brandName: json['brand']?['name'],
      stockStatus: json['stock_status'] ?? 'in_stock',
    );
  }

  String get statusLabel {
    switch (stockStatus) {
      case 'low_stock':
        return 'Stock faible';
      case 'out_of_stock':
        return 'Rupture';
      default:
        return 'En stock';
    }
  }

  Color get statusColor {
    switch (stockStatus) {
      case 'low_stock':
        return Colors.orange;
      case 'out_of_stock':
        return Colors.red;
      default:
        return Colors.green;
    }
  }
}

class StockMovement {
  final int id;
  final int productId;
  final String productName;
  final String type;
  final String typeLabel;
  final int quantity;
  final int previousQuantity;
  final int newQuantity;
  final String? notes;
  final String? userName;
  final DateTime createdAt;

  StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.typeLabel,
    required this.quantity,
    required this.previousQuantity,
    required this.newQuantity,
    this.notes,
    this.userName,
    required this.createdAt,
  });

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      productName: json['product']?['name'] ?? 'Produit',
      type: json['type'] ?? '',
      typeLabel: json['type_label'] ?? json['type'] ?? '',
      quantity: json['quantity'] ?? 0,
      previousQuantity: json['previous_quantity'] ?? 0,
      newQuantity: json['new_quantity'] ?? 0,
      notes: json['notes'],
      userName: json['user']?['name'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  String get quantityDisplay {
    final sign = quantity >= 0 ? '+' : '';
    return '$sign$quantity';
  }

  Color get quantityColor {
    if (quantity > 0) return Colors.green;
    if (quantity < 0) return Colors.red;
    return Colors.grey;
  }
}

class StockStats {
  final int totalProducts;
  final double totalStockValue;
  final double totalSalesValue;
  final double potentialProfit;
  final int lowStockCount;
  final int outOfStockCount;
  final List<CategoryStock> categories;

  StockStats({
    required this.totalProducts,
    required this.totalStockValue,
    required this.totalSalesValue,
    required this.potentialProfit,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.categories,
  });

  factory StockStats.fromJson(Map<String, dynamic> json) {
    return StockStats(
      totalProducts: json['total_products'] ?? 0,
      totalStockValue: (json['total_stock_value'] ?? 0).toDouble(),
      totalSalesValue: (json['total_sales_value'] ?? 0).toDouble(),
      potentialProfit: (json['potential_profit'] ?? 0).toDouble(),
      lowStockCount: json['low_stock_count'] ?? 0,
      outOfStockCount: json['out_of_stock_count'] ?? 0,
      categories: (json['categories'] as List? ?? [])
          .map((e) => CategoryStock.fromJson(e))
          .toList(),
    );
  }
}

class CategoryStock {
  final String category;
  final int count;
  final int totalStock;

  CategoryStock({
    required this.category,
    required this.count,
    required this.totalStock,
  });

  factory CategoryStock.fromJson(Map<String, dynamic> json) {
    return CategoryStock(
      category: json['category'] ?? 'Sans catégorie',
      count: json['count'] ?? 0,
      totalStock: json['total_stock'] ?? 0,
    );
  }
}