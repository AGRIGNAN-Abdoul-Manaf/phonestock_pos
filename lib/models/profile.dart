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
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 2).toUpperCase();
  }

  // ✅ Méthode sécurisée pour obtenir l'URL complète de la photo
  String? get fullProfilePhotoUrl {
    if (profilePhotoUrl != null && profilePhotoUrl!.isNotEmpty) {
      return profilePhotoUrl;
    }
    if (profilePhoto != null && profilePhoto!.isNotEmpty) {
      // ✅ Utiliser l'IP correcte
      return 'http://192.168.1.75:8000/storage/$profilePhoto';
    }
    return null;
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    // ✅ Récupérer l'URL de la photo depuis différentes sources
    String? photoUrl = json['profile_photo_url'] ?? json['profile_photo_url'];
    
    // ✅ Si l'URL n'est pas fournie, la construire
    if (photoUrl == null && json['profile_photo'] != null) {
      photoUrl = 'http://192.168.1.75:8000/storage/${json['profile_photo']}';
    }

    return Profile(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      storeName: json['store_name'],
      email: json['email'] ?? '',
      phone: json['phone'],
      role: json['role'] ?? 'user',
      profilePhoto: json['profile_photo'],
      profilePhotoUrl: photoUrl,
      isActive: json['is_active'] ?? true,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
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