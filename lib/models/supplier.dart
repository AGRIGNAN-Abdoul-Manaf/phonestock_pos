import 'package:flutter/material.dart';

class Supplier {
  final int id;
  final String name;
  final String? contactPerson;
  final String? email;
  final String phone;
  final String? address;
  final String? city;
  final String? country;
  final String? taxNumber;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? totalDeliveries;
  final int? totalProducts;
  final double? totalValue;
  final DateTime? lastDelivery;

  Supplier({
    required this.id,
    required this.name,
    this.contactPerson,
    this.email,
    required this.phone,
    this.address,
    this.city,
    this.country,
    this.taxNumber,
    this.notes,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.totalDeliveries,
    this.totalProducts,
    this.totalValue,
    this.lastDelivery,
  });

  String get displayName => contactPerson != null ? '$name (${contactPerson})' : name;
  String get initials => name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'S';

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

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: _toInt(json['id']),
      name: json['name'] ?? '',
      contactPerson: json['contact_person'] ?? json['contact_name'],
      email: json['email'],
      phone: json['phone'] ?? '',
      address: json['address'],
      city: json['city'],
      country: json['country'],
      taxNumber: json['tax_number'],
      notes: json['notes'],
      isActive: json['is_active'] ?? true,
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
      totalDeliveries: json['total_deliveries'] != null ? _toInt(json['total_deliveries']) : null,
      totalProducts: json['total_products'] != null ? _toInt(json['total_products']) : null,
      totalValue: json['total_value'] != null ? _toDouble(json['total_value']) : null,
      lastDelivery: json['last_delivery'] != null ? _toDateTime(json['last_delivery']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'contact_person': contactPerson,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'country': country,
      'tax_number': taxNumber,
      'notes': notes,
      'is_active': isActive,
    };
  }
}

class SupplierStats {
  final int total;
  final int active;
  final int inactive;
  final int totalDeliveries;
  final double totalValue;

  SupplierStats({
    required this.total,
    required this.active,
    required this.inactive,
    required this.totalDeliveries,
    required this.totalValue,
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

  factory SupplierStats.fromJson(Map<String, dynamic> json) {
    return SupplierStats(
      total: _toInt(json['total']),
      active: _toInt(json['active']),
      inactive: _toInt(json['inactive']),
      totalDeliveries: _toInt(json['total_deliveries']),
      totalValue: _toDouble(json['total_value']),
    );
  }
}

class SupplierDelivery {
  final int id;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? notes;
  final String? userName;
  final DateTime createdAt;

  SupplierDelivery({
    required this.id,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.notes,
    this.userName,
    required this.createdAt,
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

  factory SupplierDelivery.fromJson(Map<String, dynamic> json) {
    final product = json['product'] ?? {};
    final quantity = _toInt(json['quantity']);
    final unitPrice = _toDouble(product['purchase_price'] ?? product['unit_price']);
    
    return SupplierDelivery(
      id: _toInt(json['id']),
      productName: product['name'] ?? 'Produit',
      quantity: quantity,
      unitPrice: unitPrice,
      totalPrice: quantity * unitPrice,
      notes: json['notes'],
      userName: json['user']?['name'] ?? json['user_name'],
      createdAt: _toDateTime(json['created_at']),
    );
  }
}