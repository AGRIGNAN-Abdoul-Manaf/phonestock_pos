import 'package:flutter/material.dart';

class User {
  final int id;
  final String name;
  final String? storeName;
  final String email;
  final String? phone;
  final String role;
  final String? profilePhoto;
  final bool isActive;
  final String? lastLoginAt;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.name,
    this.storeName,
    required this.email,
    this.phone,
    required this.role,
    this.profilePhoto,
    required this.isActive,
    this.lastLoginAt,
    this.createdAt,
  });

  // ✅ Initiales de l'utilisateur
  String get initials {
    if (name.isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 1).toUpperCase();
  }

  // ✅ Libellé du rôle
  String get roleLabel {
    switch (role) {
      case 'admin':
        return 'Administrateur';
      case 'manager':
        return 'Gestionnaire';
      case 'cashier':
        return 'Caissier';
      case 'user':
        return 'Utilisateur';
      default:
        return role;
    }
  }

  // ✅ Couleur du rôle
  Color get roleColor {
    switch (role) {
      case 'admin':
        return Colors.purple;
      case 'manager':
        return Colors.blue;
      case 'cashier':
        return Colors.green;
      case 'user':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      storeName: json['store_name'],
      email: json['email'] ?? '',
      phone: json['phone'],
      role: json['role'] ?? 'user',
      profilePhoto: json['profile_photo'],
      isActive: json['is_active'] ?? true,
      lastLoginAt: json['last_login_at'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'store_name': storeName,
      'email': email,
      'phone': phone,
      'role': role,
      'profile_photo': profilePhoto,
      'is_active': isActive,
      'last_login_at': lastLoginAt,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  // ✅ Copie de l'objet
  User copyWith({
    int? id,
    String? name,
    String? storeName,
    String? email,
    String? phone,
    String? role,
    String? profilePhoto,
    bool? isActive,
    String? lastLoginAt,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      storeName: storeName ?? this.storeName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      isActive: isActive ?? this.isActive,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}