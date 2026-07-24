import 'package:flutter/material.dart'; // ✅ Import nécessaire pour Colors

class Product {
  final int id;
  final String name;
  final String sku;
  final String? barcode;
  final String? description;
  final int categoryId;
  final int? brandId;
  final double purchasePrice;
  final double sellingPrice;
  final double taxRate;
  final int stockQuantity;
  final int minStockAlert;
  final String? image;
  final List<String>? images;
  final Map<String, dynamic>? specifications;
  final bool isActive;
  final String? categoryName;
  final String? brandName;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    this.barcode,
    this.description,
    required this.categoryId,
    this.brandId,
    required this.purchasePrice,
    required this.sellingPrice,
    this.taxRate = 0,
    required this.stockQuantity,
    this.minStockAlert = 5,
    this.image,
    this.images,
    this.specifications,
    this.isActive = true,
    this.categoryName,
    this.brandName,
    required this.createdAt,
    required this.updatedAt,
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

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: _toInt(json['id']),
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      barcode: json['barcode'],
      description: json['description'],
      categoryId: _toInt(json['category_id']),
      brandId: json['brand_id'] != null ? _toInt(json['brand_id']) : null,
      purchasePrice: _toDouble(json['purchase_price']),
      sellingPrice: _toDouble(json['selling_price']),
      taxRate: _toDouble(json['tax_rate']),
      stockQuantity: _toInt(json['stock_quantity']),
      minStockAlert: _toInt(json['min_stock_alert']) ?? 5,
      image: json['image'],
      images: json['images'] != null && json['images'] is List
          ? List<String>.from(json['images'])
          : null,
      specifications: json['specifications'],
      isActive: json['is_active'] ?? true,
      categoryName: json['category'] != null && json['category'] is Map
          ? json['category']['name']
          : json['category_name'],
      brandName: json['brand'] != null && json['brand'] is Map
          ? json['brand']['name']
          : json['brand_name'],
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'barcode': barcode,
      'description': description,
      'category_id': categoryId,
      'brand_id': brandId,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'tax_rate': taxRate,
      'stock_quantity': stockQuantity,
      'min_stock_alert': minStockAlert,
      'image': image,
      'images': images,
      'specifications': specifications,
      'is_active': isActive,
    };
  }

  // ✅ Getters pour le statut du stock
  String get stockStatus {
    if (stockQuantity <= 0) return 'Rupture';
    if (stockQuantity <= minStockAlert) return 'Stock faible';
    return 'En stock';
  }

  Color get stockStatusColor {
    if (stockQuantity <= 0) return Colors.red;
    if (stockQuantity <= minStockAlert) return Colors.orange;
    return Colors.green;
  }

  // ✅ Getter pour le prix formaté
  String get formattedPurchasePrice => '${purchasePrice.toStringAsFixed(0)} CFA';
  String get formattedSellingPrice => '${sellingPrice.toStringAsFixed(0)} CFA';

  // ✅ Getter pour la marge bénéficiaire
  double get profitMargin {
    if (purchasePrice == 0) return 0;
    return ((sellingPrice - purchasePrice) / purchasePrice) * 100;
  }

  String get formattedProfitMargin => '${profitMargin.toStringAsFixed(1)}%';
}

// ✅ ProductFilters (inchangé)
class ProductFilters {
  String? search;
  int? categoryId;
  int? brandId;
  String? stockStatus;
  bool? isActive;
  String? sortBy;
  String? sortOrder;
  int? perPage;

  ProductFilters({
    this.search,
    this.categoryId,
    this.brandId,
    this.stockStatus,
    this.isActive,
    this.sortBy,
    this.sortOrder,
    this.perPage,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (search != null && search!.isNotEmpty) params['search'] = search;
    if (categoryId != null) params['category_id'] = categoryId;
    if (brandId != null) params['brand_id'] = brandId;
    if (stockStatus != null && stockStatus!.isNotEmpty) params['stock_status'] = stockStatus;
    if (isActive != null) params['is_active'] = isActive;
    if (sortBy != null && sortBy!.isNotEmpty) params['sort_by'] = sortBy;
    if (sortOrder != null && sortOrder!.isNotEmpty) params['sort_order'] = sortOrder;
    if (perPage != null) params['per_page'] = perPage;
    return params;
  }
}

// ✅ ProductResponse
class ProductResponse {
  final bool success;
  final List<Product> data;
  final int currentPage;
  final int total;
  final int perPage;
  final int lastPage;

  ProductResponse({
    required this.success,
    required this.data,
    required this.currentPage,
    required this.total,
    required this.perPage,
    required this.lastPage,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final dataList = json['data']?['data'] as List? ?? [];
    final pagination = json['data'] ?? {};

    return ProductResponse(
      success: json['success'] ?? false,
      data: dataList.map((e) => Product.fromJson(e)).toList(),
      currentPage: pagination['current_page'] ?? 1,
      total: pagination['total'] ?? 0,
      perPage: pagination['per_page'] ?? 15,
      lastPage: pagination['last_page'] ?? 1,
    );
  }
}