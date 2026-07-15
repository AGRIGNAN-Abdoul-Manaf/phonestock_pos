import 'package:flutter/material.dart';

class DashboardStats {
  final Metrics metrics;
  final List<TopProduct> topProducts;
  final Charts charts;

  DashboardStats({
    required this.metrics,
    required this.topProducts,
    required this.charts,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      metrics: Metrics.fromJson(json['metrics'] ?? {}),
      topProducts: (json['top_products'] as List? ?? [])
          .map((e) => TopProduct.fromJson(e))
          .toList(),
      charts: Charts.fromJson(json['charts'] ?? {}),
    );
  }
}

class Metrics {
  final int totalProducts;
  final int todaySales;
  final double todayRevenue;
  final double monthlyRevenue;
  final int totalCustomers;
  final int outOfStock;
  final int lowStock;
  final int repairsInProgress;

  Metrics({
    required this.totalProducts,
    required this.todaySales,
    required this.todayRevenue,
    required this.monthlyRevenue,
    required this.totalCustomers,
    required this.outOfStock,
    required this.lowStock,
    required this.repairsInProgress,
  });

  factory Metrics.fromJson(Map<String, dynamic> json) {
    return Metrics(
      totalProducts: _parseInt(json['total_products']),
      todaySales: _parseInt(json['today_sales']),
      todayRevenue: _parseDouble(json['today_revenue']),
      monthlyRevenue: _parseDouble(json['monthly_revenue']),
      totalCustomers: _parseInt(json['total_customers']),
      outOfStock: _parseInt(json['out_of_stock']),
      lowStock: _parseInt(json['low_stock']),
      repairsInProgress: _parseInt(json['repairs_in_progress']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    if (value is int) return value.toDouble();
    return 0.0;
  }
}

class TopProduct {
  final int id;
  final String name;
  final int totalSold;
  final double totalRevenue;
  final String? image;
  final double price;

  TopProduct({
    required this.id,
    required this.name,
    required this.totalSold,
    required this.totalRevenue,
    this.image,
    required this.price,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    return TopProduct(
      id: _parseInt(json['id']),
      name: json['name'] ?? 'Produit',
      totalSold: _parseInt(json['total_sold']),
      totalRevenue: _parseDouble(json['total_revenue']),
      image: json['image'],
      price: _parseDouble(json['price']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    if (value is int) return value.toDouble();
    return 0.0;
  }
}

class Charts {
  final List<SaleByHour> salesByHour;
  final List<SaleLast7Days> salesLast7Days;

  Charts({
    required this.salesByHour,
    required this.salesLast7Days,
  });

  factory Charts.fromJson(Map<String, dynamic> json) {
    return Charts(
      salesByHour: (json['sales_by_hour'] as List? ?? [])
          .map((e) => SaleByHour.fromJson(e))
          .toList(),
      salesLast7Days: (json['sales_last_7_days'] as List? ?? [])
          .map((e) => SaleLast7Days.fromJson(e))
          .toList(),
    );
  }
}

class SaleByHour {
  final String hour;
  final int count;
  final double revenue;

  SaleByHour({
    required this.hour,
    required this.count,
    required this.revenue,
  });

  factory SaleByHour.fromJson(Map<String, dynamic> json) {
    return SaleByHour(
      hour: json['hour'] ?? '',
      count: Metrics._parseInt(json['count']),
      revenue: Metrics._parseDouble(json['revenue']),
    );
  }
}

class SaleLast7Days {
  final String date;
  final int count;
  final double revenue;

  SaleLast7Days({
    required this.date,
    required this.count,
    required this.revenue,
  });

  factory SaleLast7Days.fromJson(Map<String, dynamic> json) {
    return SaleLast7Days(
      date: json['date'] ?? '',
      count: Metrics._parseInt(json['count']),
      revenue: Metrics._parseDouble(json['revenue']),
    );
  }
}

class RecentActivity {
  final String type;
  final int id;
  final String title;
  final String message;
  final String? amount;
  final String? status;
  final String time;

  RecentActivity({
    required this.type,
    required this.id,
    required this.title,
    required this.message,
    this.amount,
    this.status,
    required this.time,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) {
    return RecentActivity(
      type: json['type'] ?? '',
      id: Metrics._parseInt(json['id']),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      amount: json['amount'],
      status: json['status'],
      time: json['time'] ?? '',
    );
  }
}

class NotificationItem {
  final int id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final Map<String, dynamic>? data;
  final String time;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.data,
    required this.time,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: Metrics._parseInt(json['id']),
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? '',
      isRead: json['is_read'] ?? false,
      data: json['data'],
      time: json['time'] ?? '',
    );
  }
}

class NotificationResponse {
  final int unreadCount;
  final List<NotificationItem> notifications;

  NotificationResponse({
    required this.unreadCount,
    required this.notifications,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      unreadCount: Metrics._parseInt(json['unread_count']),
      notifications: (json['notifications'] as List? ?? [])
          .map((e) => NotificationItem.fromJson(e))
          .toList(),
    );
  }
}