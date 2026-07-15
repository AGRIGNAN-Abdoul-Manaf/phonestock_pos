import 'package:flutter/material.dart';  // ✅ Import nécessaire pour Colors
import 'package:phonestock_pos/models/category.dart';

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

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      barcode: json['barcode'],
      description: json['description'],
      categoryId: json['category_id'] ?? 0,
      brandId: json['brand_id'],
      purchasePrice: (json['purchase_price'] ?? 0).toDouble(),
      sellingPrice: (json['selling_price'] ?? 0).toDouble(),
      taxRate: (json['tax_rate'] ?? 0).toDouble(),
      stockQuantity: json['stock_quantity'] ?? 0,
      minStockAlert: json['min_stock_alert'] ?? 5,
      image: json['image'],
      images: json['images'] != null ? List<String>.from(json['images']) : null,
      specifications: json['specifications'],
      isActive: json['is_active'] ?? true,
      categoryName: json['category'] != null ? json['category']['name'] : null,
      brandName: json['brand'] != null ? json['brand']['name'] : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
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

  String get stockStatus {
    if (stockQuantity <= 0) return 'Rupture';
    if (stockQuantity <= minStockAlert) return 'Stock faible';
    return 'En stock';
  }

  // ✅ Maintenant Color est accessible grâce à l'import flutter/material.dart
  Color get stockStatusColor {
    if (stockQuantity <= 0) return Colors.red;
    if (stockQuantity <= minStockAlert) return Colors.orange;
    return Colors.green;
  }
}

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