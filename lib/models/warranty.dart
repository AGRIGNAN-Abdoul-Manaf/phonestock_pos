import 'package:flutter/material.dart';
import 'product.dart';
import 'customer.dart';

class Warranty {
  final int id;
  final int productId;
  final String? productName;
  final int customerId;
  final String? customerName;
  final int saleId;
  final DateTime purchaseDate;
  final int durationMonths;
  final DateTime expiryDate;
  final String status;
  final String? terms;
  final int? daysRemaining;
  final bool isExpired;
  final DateTime createdAt;
  final DateTime updatedAt;

  Warranty({
    required this.id,
    required this.productId,
    this.productName,
    required this.customerId,
    this.customerName,
    required this.saleId,
    required this.purchaseDate,
    required this.durationMonths,
    required this.expiryDate,
    required this.status,
    this.terms,
    this.daysRemaining,
    this.isExpired = false,
    required this.createdAt,
    required this.updatedAt,
  });

  String get statusLabel {
    switch (status) {
      case 'active':
        return 'Actif';
      case 'expired':
        return 'Expiré';
      case 'claimed':
        return 'Réclamé';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'expired':
        return Colors.red;
      case 'claimed':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case 'active':
        return Icons.check_circle;
      case 'expired':
        return Icons.cancel;
      case 'claimed':
        return Icons.warning;
      default:
        return Icons.help;
    }
  }

  String get statusEmoji {
    switch (status) {
      case 'active':
        return '✅';
      case 'expired':
        return '❌';
      case 'claimed':
        return '⚠️';
      default:
        return '❓';
    }
  }

  String get daysRemainingText {
    if (isExpired) return 'Expirée';
    if (daysRemaining == null) return 'N/A';
    if (daysRemaining! == 0) return 'Expire aujourd\'hui';
    if (daysRemaining! == 1) return '1 jour restant';
    return '${daysRemaining} jours restants';
  }

  Color get daysRemainingColor {
    if (isExpired) return Colors.red;
    if (daysRemaining == null) return Colors.grey;
    if (daysRemaining! <= 7) return Colors.red;
    if (daysRemaining! <= 30) return Colors.orange;
    return Colors.green;
  }

  factory Warranty.fromJson(Map<String, dynamic> json) {
    return Warranty(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      productName: json['product']?['name'],
      customerId: json['customer_id'] ?? 0,
      customerName: json['customer']?['name'] ?? json['customer']?['full_name'],
      saleId: json['sale_id'] ?? 0,
      purchaseDate: DateTime.parse(json['purchase_date'] ?? DateTime.now().toIso8601String()),
      durationMonths: json['duration_months'] ?? 0,
      expiryDate: DateTime.parse(json['expiry_date'] ?? DateTime.now().toIso8601String()),
      status: json['status'] ?? 'active',
      terms: json['terms'],
      daysRemaining: json['days_remaining'],
      isExpired: json['is_expired'] ?? false,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'customer_id': customerId,
      'sale_id': saleId,
      'purchase_date': purchaseDate.toIso8601String().substring(0, 10),
      'duration_months': durationMonths,
      'terms': terms,
    };
  }
}

class WarrantyStats {
  final int total;
  final int active;
  final int expired;
  final int claimed;
  final int expiringSoon;
  final double averageDuration;

  WarrantyStats({
    required this.total,
    required this.active,
    required this.expired,
    required this.claimed,
    required this.expiringSoon,
    required this.averageDuration,
  });

  factory WarrantyStats.fromJson(Map<String, dynamic> json) {
    return WarrantyStats(
      total: json['total'] ?? 0,
      active: json['active'] ?? 0,
      expired: json['expired'] ?? 0,
      claimed: json['claimed'] ?? 0,
      expiringSoon: json['expiring_soon'] ?? 0,
      averageDuration: (json['average_duration'] ?? 0).toDouble(),
    );
  }
}