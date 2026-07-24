import 'package:flutter/material.dart';
import 'customer.dart';
import 'user.dart';

class Repair {
  final int id;
  final String repairNumber;
  final int customerId;
  final String? customerName;
  final String deviceType;
  final String deviceModel;
  final String? imei;
  final String? serialNumber;
  final String issueDescription;
  final String? diagnostic;
  final double? estimatedCost;
  final double? finalCost;
  final String status;
  final int? technicianId;
  final String? technicianName;
  final DateTime receivedDate;
  final DateTime? completedDate;
  final DateTime? deliveredDate;
  final String? notes;

  Repair({
    required this.id,
    required this.repairNumber,
    required this.customerId,
    this.customerName,
    required this.deviceType,
    required this.deviceModel,
    this.imei,
    this.serialNumber,
    required this.issueDescription,
    this.diagnostic,
    this.estimatedCost,
    this.finalCost,
    required this.status,
    this.technicianId,
    this.technicianName,
    required this.receivedDate,
    this.completedDate,
    this.deliveredDate,
    this.notes,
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

  // ✅ Méthode sécurisée pour parser une date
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

  String get statusLabel {
    switch (status) {
      case 'received':
        return 'Reçu';
      case 'diagnostic':
        return 'Diagnostic';
      case 'in_progress':
        return 'En réparation';
      case 'completed':
        return 'Terminé';
      case 'delivered':
        return 'Livré';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'received':
        return Colors.orange;
      case 'diagnostic':
        return Colors.blue;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'delivered':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case 'received':
        return Icons.inbox;
      case 'diagnostic':
        return Icons.medical_services;
      case 'in_progress':
        return Icons.build;
      case 'completed':
        return Icons.check_circle;
      case 'delivered':
        return Icons.delivery_dining;
      default:
        return Icons.help;
    }
  }

  factory Repair.fromJson(Map<String, dynamic> json) {
    // ✅ Récupérer le nom du client
    String? customerName;
    if (json['customer'] != null && json['customer'] is Map) {
      customerName = json['customer']['name'] ?? json['customer']['full_name'];
    } else {
      customerName = json['customer_name'];
    }

    // ✅ Récupérer le nom du technicien
    String? technicianName;
    if (json['technician'] != null && json['technician'] is Map) {
      technicianName = json['technician']['name'];
    } else {
      technicianName = json['technician_name'];
    }

    return Repair(
      id: _toInt(json['id']),
      repairNumber: json['repair_number'] ?? '',
      customerId: _toInt(json['customer_id']),
      customerName: customerName,
      deviceType: json['device_type'] ?? '',
      deviceModel: json['device_model'] ?? '',
      imei: json['imei'],
      serialNumber: json['serial_number'],
      issueDescription: json['issue_description'] ?? '',
      diagnostic: json['diagnostic'],
      estimatedCost: _toDouble(json['estimated_cost']),
      finalCost: _toDouble(json['final_cost']),
      status: json['status'] ?? 'received',
      technicianId: json['technician_id'] != null ? _toInt(json['technician_id']) : null,
      technicianName: technicianName,
      receivedDate: _toDateTime(json['received_date']),
      completedDate: json['completed_date'] != null 
          ? _toDateTime(json['completed_date']) 
          : null,
      deliveredDate: json['delivered_date'] != null 
          ? _toDateTime(json['delivered_date']) 
          : null,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'device_type': deviceType,
      'device_model': deviceModel,
      'imei': imei,
      'serial_number': serialNumber,
      'issue_description': issueDescription,
      'diagnostic': diagnostic,
      'estimated_cost': estimatedCost,
      'final_cost': finalCost,
      'status': status,
      'technician_id': technicianId,
      'notes': notes,
    };
  }
}

class RepairStats {
  final int total;
  final Map<String, RepairStatusStats> byStatus;
  final double totalEstimatedCost;
  final double totalFinalCost;
  final double averageCost;
  final int completed;
  final int inProgress;
  final int received;

  RepairStats({
    required this.total,
    required this.byStatus,
    required this.totalEstimatedCost,
    required this.totalFinalCost,
    required this.averageCost,
    required this.completed,
    required this.inProgress,
    required this.received,
  });

  // ✅ Méthodes sécurisées pour les statistiques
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

  factory RepairStats.fromJson(Map<String, dynamic> json) {
    final byStatus = <String, RepairStatusStats>{};
    if (json['by_status'] != null && json['by_status'] is Map) {
      json['by_status'].forEach((key, value) {
        if (value is Map) {
          byStatus[key] = RepairStatusStats.fromJson(Map<String, dynamic>.from(value));
        }
      });
    }

    return RepairStats(
      total: _toInt(json['total']),
      byStatus: byStatus,
      totalEstimatedCost: _toDouble(json['total_estimated_cost']),
      totalFinalCost: _toDouble(json['total_final_cost']),
      averageCost: _toDouble(json['average_cost']),
      completed: _toInt(json['completed']),
      inProgress: _toInt(json['in_progress']),
      received: _toInt(json['received']),
    );
  }
}

class RepairStatusStats {
  final String label;
  final int count;

  RepairStatusStats({
    required this.label,
    required this.count,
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

  factory RepairStatusStats.fromJson(Map<String, dynamic> json) {
    return RepairStatusStats(
      label: json['label'] ?? '',
      count: _toInt(json['count']),
    );
  }
}