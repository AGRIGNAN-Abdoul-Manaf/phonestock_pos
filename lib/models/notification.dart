import 'package:flutter/material.dart';

class NotificationItem {
  final int id;
  final int userId;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final Map<String, dynamic>? data;
  final String? link;
  final String? icon;
  final String? color;
  final String? typeLabel;
  final String? timeAgo;
  final DateTime createdAt;
  final DateTime updatedAt;

  NotificationItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.data,
    this.link,
    this.icon,
    this.color,
    this.typeLabel,
    this.timeAgo,
    required this.createdAt,
    required this.updatedAt,
  });

  static Map<String, String> get typeIcons {
    return {
      'sale': 'shopping_cart',
      'product': 'inventory_2',
      'stock_low': 'warning',
      'stock_out': 'warning_amber',
      'repair_completed': 'build',
      'warranty_expired': 'shield_off',
      'system': 'notifications',
    };
  }

  static Map<String, Color> get typeColors {
    return {
      'sale': Colors.green,
      'product': Colors.blue,
      'stock_low': Colors.orange,
      'stock_out': Colors.red,
      'repair_completed': Colors.purple,
      'warranty_expired': Colors.pink,
      'system': Colors.grey,
    };
  }

  static Map<String, String> get typeLabels {
    return {
      'sale': 'Nouvelle vente',
      'product': 'Nouveau produit',
      'stock_low': 'Stock faible',
      'stock_out': 'Rupture de stock',
      'repair_completed': 'Réparation terminée',
      'warranty_expired': 'Garantie expirée',
      'system': 'Système',
    };
  }

  String get typeLabelText => typeLabels[type] ?? type;
  Color get typeColor => typeColors[type] ?? Colors.grey;
  String get typeIcon => typeIcons[type] ?? 'notifications';

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'system',
      isRead: json['is_read'] ?? false,
      data: json['data'],
      link: json['link'],
      icon: json['icon'],
      color: json['color'],
      typeLabel: json['type_label'],
      timeAgo: json['time_ago'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'title': title,
      'message': message,
      'type': type,
      'data': data,
      'link': link,
    };
  }
}

class NotificationStats {
  final int total;
  final int unread;
  final int read;
  final List<NotificationTypeCount> byType;

  NotificationStats({
    required this.total,
    required this.unread,
    required this.read,
    required this.byType,
  });

  factory NotificationStats.fromJson(Map<String, dynamic> json) {
    return NotificationStats(
      total: json['total'] ?? 0,
      unread: json['unread'] ?? 0,
      read: json['read'] ?? 0,
      byType: (json['by_type'] as List? ?? [])
          .map((e) => NotificationTypeCount.fromJson(e))
          .toList(),
    );
  }
}

class NotificationTypeCount {
  final String type;
  final String label;
  final int count;

  NotificationTypeCount({
    required this.type,
    required this.label,
    required this.count,
  });

  factory NotificationTypeCount.fromJson(Map<String, dynamic> json) {
    return NotificationTypeCount(
      type: json['type'] ?? '',
      label: json['label'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}