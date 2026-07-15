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
    return Repair(
      id: json['id'] ?? 0,
      repairNumber: json['repair_number'] ?? '',
      customerId: json['customer_id'] ?? 0,
      customerName: json['customer']?['name'],
      deviceType: json['device_type'] ?? '',
      deviceModel: json['device_model'] ?? '',
      imei: json['imei'],
      serialNumber: json['serial_number'],
      issueDescription: json['issue_description'] ?? '',
      diagnostic: json['diagnostic'],
      estimatedCost: json['estimated_cost']?.toDouble(),
      finalCost: json['final_cost']?.toDouble(),
      status: json['status'] ?? 'received',
      technicianId: json['technician_id'],
      technicianName: json['technician']?['name'],
      receivedDate: DateTime.parse(json['received_date'] ?? DateTime.now().toIso8601String()),
      completedDate: json['completed_date'] != null 
          ? DateTime.parse(json['completed_date']) 
          : null,
      deliveredDate: json['delivered_date'] != null 
          ? DateTime.parse(json['delivered_date']) 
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

  factory RepairStats.fromJson(Map<String, dynamic> json) {
    final byStatus = <String, RepairStatusStats>{};
    if (json['by_status'] != null) {
      json['by_status'].forEach((key, value) {
        byStatus[key] = RepairStatusStats.fromJson(value);
      });
    }

    return RepairStats(
      total: json['total'] ?? 0,
      byStatus: byStatus,
      totalEstimatedCost: (json['total_estimated_cost'] ?? 0).toDouble(),
      totalFinalCost: (json['total_final_cost'] ?? 0).toDouble(),
      averageCost: (json['average_cost'] ?? 0).toDouble(),
      completed: json['completed'] ?? 0,
      inProgress: json['in_progress'] ?? 0,
      received: json['received'] ?? 0,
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

  factory RepairStatusStats.fromJson(Map<String, dynamic> json) {
    return RepairStatusStats(
      label: json['label'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}