class Profile {
  final int id;
  final String name;
  final String? storeName;
  final String email;
  final String? phone;
  final String role;
  final String? profilePhoto;
  final String? profilePhotoUrl;
  final bool isActive;
  final DateTime? lastLoginAt;
  final DateTime createdAt;

  Profile({
    required this.id,
    required this.name,
    this.storeName,
    required this.email,
    this.phone,
    required this.role,
    this.profilePhoto,
    this.profilePhotoUrl,
    required this.isActive,
    this.lastLoginAt,
    required this.createdAt,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 2).toUpperCase();
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      storeName: json['store_name'],
      email: json['email'] ?? '',
      phone: json['phone'],
      role: json['role'] ?? 'user',
      profilePhoto: json['profile_photo'],
      profilePhotoUrl: json['profile_photo_url'],
      isActive: json['is_active'] ?? true,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'])
          : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'store_name': storeName,
      'email': email,
      'phone': phone,
    };
  }
}