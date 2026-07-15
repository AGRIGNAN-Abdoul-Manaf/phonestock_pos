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
    return Customer(
      id: json['id'] ?? 0,
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'],
      phone: json['phone'] ?? '',
      address: json['address'],
      city: json['city'],
      country: json['country'],
      totalPurchases: (json['total_purchases'] ?? 0).toDouble(),
      purchaseCount: json['purchase_count'] ?? 0,
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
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
    return CustomerStats(
      total: json['total'] ?? 0,
      active: json['active'] ?? 0,
      inactive: json['inactive'] ?? 0,
      newThisMonth: json['new_this_month'] ?? 0,
      totalSpent: (json['total_spent'] ?? 0).toDouble(),
      averageSpent: (json['average_spent'] ?? 0).toDouble(),
    );
  }
}