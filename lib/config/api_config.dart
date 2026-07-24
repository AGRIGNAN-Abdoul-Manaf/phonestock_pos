// lib/config/api_config.dart

class ApiConfig {
  // 🔥 REMPLACEZ PAR L'IP DE VOTRE SERVEUR LARAVEL
  static const String baseUrl = 'http://192.168.1.75:8000';
  
  // URLs de l'API
  static const String apiUrl = '$baseUrl/api';
  
  // 🔑 Endpoints d'authentification
  static const String login = '$apiUrl/login';
  static const String register = '$apiUrl/register';
  static const String logout = '$apiUrl/logout';
  static const String profile = '$apiUrl/profile';
  static const String uploadPhoto = '$apiUrl/profile/upload-photo';
  
  // 📦 Endpoints des produits
  static const String products = '$apiUrl/products';
  
  // 📂 Endpoints des catégories et marques
  static const String categories = '$apiUrl/categories';
  static const String brands = '$apiUrl/brands';
  
  // 📊 Endpoints du stock
  static const String stockMovements = '$apiUrl/stock-movements';
  
  // 👥 Endpoints des clients
  static const String customers = '$apiUrl/customers';
  
  // 💰 Endpoints des ventes
  static const String sales = '$apiUrl/sales';
  
  // 🔧 Endpoints des réparations
  static const String repairs = '$apiUrl/repairs';
  
  // 🛡️ Endpoints des garanties
  static const String warranties = '$apiUrl/warranties';
  
  // 📈 Endpoints des rapports
  static const String reports = '$apiUrl/reports';
  
  // ⚙️ Endpoints des paramètres
  static const String settings = '$apiUrl/settings';
  
  // 🖼️ URL pour les images (storage)
  static String getStorageUrl(String path) {
    if (path.isEmpty) return '';
    return '$baseUrl/storage/$path';
  }
  
  // 🖼️ URL pour les photos de profil
  static String getProfilePhotoUrl(String path) {
    if (path.isEmpty) return '';
    return '$baseUrl/storage/$path';
  }
}