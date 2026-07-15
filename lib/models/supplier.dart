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

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      contactPerson: json['contact_person'],
      email: json['email'],
      phone: json['phone'] ?? '',
      address: json['address'],
      city: json['city'],
      country: json['country'],
      taxNumber: json['tax_number'],
      notes: json['notes'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
      totalDeliveries: json['total_deliveries'],
      totalProducts: json['total_products'],
      totalValue: json['total_value']?.toDouble(),
      lastDelivery: json['last_delivery'] != null 
          ? DateTime.parse(json['last_delivery']) 
          : null,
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

  factory SupplierStats.fromJson(Map<String, dynamic> json) {
    return SupplierStats(
      total: json['total'] ?? 0,
      active: json['active'] ?? 0,
      inactive: json['inactive'] ?? 0,
      totalDeliveries: json['total_deliveries'] ?? 0,
      totalValue: (json['total_value'] ?? 0).toDouble(),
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

  factory SupplierDelivery.fromJson(Map<String, dynamic> json) {
    return SupplierDelivery(
      id: json['id'] ?? 0,
      productName: json['product']?['name'] ?? 'Produit',
      quantity: json['quantity'] ?? 0,
      unitPrice: json['product']?['purchase_price']?.toDouble() ?? 0,
      totalPrice: (json['quantity'] ?? 0) * (json['product']?['purchase_price']?.toDouble() ?? 0),
      notes: json['notes'],
      userName: json['user']?['name'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}