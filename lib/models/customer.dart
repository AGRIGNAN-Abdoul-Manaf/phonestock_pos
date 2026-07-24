class Customer {
  final int id;
  final String firstName;
  final String lastName;
  final String? email;
  final String phone;
  final String? address;
  final String? city;
  final String? country;
  final double totalPurchases;
  final int purchaseCount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Customer({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.email,
    required this.phone,
    this.address,
    this.city,
    this.country,
    this.totalPurchases = 0,
    this.purchaseCount = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';
  String get initials => '${firstName[0]}${lastName[0]}'.toUpperCase();

  factory Customer.fromJson(Map<String, dynamic> json) {
    // ✅ Fonction pour convertir en double de manière sécurisée
    double _toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // ✅ Fonction pour convertir en int de manière sécurisée
    int _toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return Customer(
      id: _toInt(json['id']),
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'],
      phone: json['phone'] ?? '',
      address: json['address'],
      city: json['city'],
      country: json['country'],
      totalPurchases: _toDouble(json['total_purchases']),
      purchaseCount: _toInt(json['purchase_count']),
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'country': country,
      'is_active': isActive,
    };
  }
}

class CustomerStats {
  final int total;
  final int active;
  final int inactive;
  final int newThisMonth;
  final double totalSpent;
  final double averageSpent;

  CustomerStats({
    required this.total,
    required this.active,
    required this.inactive,
    required this.newThisMonth,
    required this.totalSpent,
    required this.averageSpent,
  });

  factory CustomerStats.fromJson(Map<String, dynamic> json) {
    // ✅ Fonction pour convertir en double de manière sécurisée
    double _toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int _toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return CustomerStats(
      total: _toInt(json['total']),
      active: _toInt(json['active']),
      inactive: _toInt(json['inactive']),
      newThisMonth: _toInt(json['new_this_month']),
      totalSpent: _toDouble(json['total_spent']),
      averageSpent: _toDouble(json['average_spent']),
    );
  }
}