import 'package:flutter/material.dart';

class Category {
  final int id;
  final String name;
  final String? slug;
  final String? description;
  final String? icon;
  final String? color;
  final bool isActive;
  final int? productsCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Category({
    required this.id,
    required this.name,
    this.slug,
    this.description,
    this.icon,
    this.color,
    this.isActive = true,
    this.productsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  // ✅ Méthodes sécurisées de conversion
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is bool) return value ? 1 : 0;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }

  static bool _toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      if (value == '1' || value == 'true' || value == 'True') return true;
      if (value == '0' || value == 'false' || value == 'False') return false;
      final parsed = int.tryParse(value);
      return parsed == 1;
    }
    return false;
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

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: _toInt(json['id']),
      name: json['name'] ?? '',
      slug: json['slug'],
      description: json['description'],
      icon: json['icon'],
      color: json['color'],
      isActive: _toBool(json['is_active']),
      productsCount: json['products_count'] != null ? _toInt(json['products_count']) : null,
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'icon': icon,
      'color': color,
      'is_active': isActive,
      'products_count': productsCount,
    };
  }

  // ✅ Getter pour la couleur (avec fallback)
  Color get categoryColor {
    if (color != null && color!.isNotEmpty) {
      try {
        final colorStr = color!.replaceFirst('#', '');
        if (colorStr.length == 6) {
          return Color(int.parse('0xff$colorStr'));
        }
      } catch (e) {
        // Si erreur, retourner la couleur par défaut
      }
    }
    return const Color(0xFF2563EB);
  }

  // ✅ Getter pour le libellé du statut
  String get statusLabel => isActive ? 'Actif' : 'Inactif';

  // ✅ Getter pour la couleur du statut
  Color get statusColor => isActive ? Colors.green : Colors.red;

  // ✅ Getter pour les initiales
  String get initials {
    if (name.isEmpty) return 'C';
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name.substring(0, 1).toUpperCase();
  }
}

class Brand {
  final int id;
  final String name;
  final String? description;
  final String? logo;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Brand({
    required this.id,
    required this.name,
    this.description,
    this.logo,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  // ✅ Méthodes sécurisées de conversion
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is bool) return value ? 1 : 0;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }

  static bool _toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      if (value == '1' || value == 'true' || value == 'True') return true;
      if (value == '0' || value == 'false' || value == 'False') return false;
      final parsed = int.tryParse(value);
      return parsed == 1;
    }
    return false;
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

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: _toInt(json['id']),
      name: json['name'] ?? '',
      description: json['description'],
      logo: json['logo'],
      isActive: _toBool(json['is_active']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'logo': logo,
      'is_active': isActive,
    };
  }

  // ✅ Getter pour le libellé du statut
  String get statusLabel => isActive ? 'Actif' : 'Inactif';

  // ✅ Getter pour la couleur du statut
  Color get statusColor => isActive ? Colors.green : Colors.red;

  // ✅ Getter pour les initiales
  String get initials {
    if (name.isEmpty) return 'B';
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name.substring(0, 1).toUpperCase();
  }

  // ✅ Getter pour l'URL du logo
  String? get logoUrl {
    if (logo == null || logo!.isEmpty) return null;
    if (logo!.startsWith('http')) return logo;
    return 'http://192.168.1.75:8000/storage/$logo';
  }
}