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

  // ✅ Méthode sécurisée pour convertir en double
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(',', '.').trim();
      final parsed = double.tryParse(cleaned);
      return parsed ?? 0.0;
    }
    return 0.0;
  }

  // ✅ Méthode sécurisée pour convertir en int
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }

  // ✅ Méthode pour parser une date
  static DateTime _toDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  factory StockProduct.fromJson(Map<String, dynamic> json) {
    return StockProduct(
      id: _toInt(json['id']),
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      barcode: json['barcode'],
      stockQuantity: _toInt(json['stock_quantity']),
      minStockAlert: _toInt(json['min_stock_alert']),
      purchasePrice: _toDouble(json['purchase_price']),
      sellingPrice: _toDouble(json['selling_price']),
      image: json['image'],
      categoryName: json['category']?['name'] ?? json['category_name'],
      brandName: json['brand']?['name'] ?? json['brand_name'],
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

  // ✅ Méthodes sécurisées
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }

  static DateTime _toDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: _toInt(json['id']),
      productId: _toInt(json['product_id']),
      productName: json['product']?['name'] ?? 'Produit',
      type: json['type'] ?? '',
      typeLabel: json['type_label'] ?? json['type'] ?? '',
      quantity: _toInt(json['quantity']),
      previousQuantity: _toInt(json['previous_quantity']),
      newQuantity: _toInt(json['new_quantity']),
      notes: json['notes'],
      userName: json['user']?['name'],
      createdAt: _toDateTime(json['created_at']),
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

  // ✅ Méthodes sécurisées
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(',', '.').trim();
      final parsed = double.tryParse(cleaned);
      return parsed ?? 0.0;
    }
    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }

  factory StockStats.fromJson(Map<String, dynamic> json) {
    return StockStats(
      totalProducts: _toInt(json['total_products']),
      totalStockValue: _toDouble(json['total_stock_value']),
      totalSalesValue: _toDouble(json['total_sales_value']),
      potentialProfit: _toDouble(json['potential_profit']),
      lowStockCount: _toInt(json['low_stock_count']),
      outOfStockCount: _toInt(json['out_of_stock_count']),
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

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }

  factory CategoryStock.fromJson(Map<String, dynamic> json) {
    return CategoryStock(
      category: json['category'] ?? 'Sans catégorie',
      count: _toInt(json['count']),
      totalStock: _toInt(json['total_stock']),
    );
  }
}