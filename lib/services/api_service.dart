import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ✅ URL de base sans slash à la fin
  static const String baseUrl = 'http://192.168.1.75:8000/api';
  // static const String baseUrl = 'http://localhost:8000/api';
  // static const String baseUrl = 'http://192.168.1.100:8000/api';
  
  final SharedPreferences? _prefs;

  ApiService() : _prefs = null;

  Map<String, String> _headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ✅ Méthode utilitaire pour nettoyer l'endpoint (supprimer les slashs en trop)
  String _cleanEndpoint(String endpoint) {
    String clean = endpoint;
    // Supprimer le slash au début s'il existe
    if (clean.startsWith('/')) {
      clean = clean.substring(1);
    }
    // Supprimer le slash à la fin s'il existe
    if (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }

  // ============================================
  // STORAGE METHODS
  // ============================================

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    print('✅ [Storage] Token sauvegardé');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    print('ℹ️ [Storage] Token récupéré: ${token != null ? 'Oui' : 'Non'}');
    return token;
  }

  Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    print('🗑️ [Storage] Token supprimé');
  }

  Future<void> saveUser(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(userData));
    print('✅ [Storage] Utilisateur sauvegardé');
  }

  Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? userData = prefs.getString('user_data');
    if (userData != null) {
      return jsonDecode(userData);
    }
    return null;
  }

  Future<void> deleteUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    print('🗑️ [Storage] Utilisateur supprimé');
  }

  // ============================================
  // AUTHENTICATION METHODS
  // ============================================

  // ✅ Inscription
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      print('📤 [API] Envoi requête inscription...');
      final url = Uri.parse('$baseUrl/${_cleanEndpoint('register')}');
      print('📤 [API] URL: $url');
      print('📤 [API] Data: $data');
      
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      print('📥 [API] Status: ${response.statusCode}');
      print('📥 [API] Body: ${response.body}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        print('✅ [API] Inscription réussie');
        if (responseData['data'] != null) {
          if (responseData['data']['token'] != null) {
            await saveToken(responseData['data']['token']);
          }
          if (responseData['data']['user'] != null) {
            await saveUser(responseData['data']['user']);
          }
        }
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de l\'inscription');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ Connexion
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('📤 [API] Tentative de connexion pour: $email');
      final url = Uri.parse('$baseUrl/${_cleanEndpoint('login')}');
      print('📤 [API] URL: $url');
      
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      print('📥 [API] Status: ${response.statusCode}');
      print('📥 [API] Body: ${response.body}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        print('✅ [API] Connexion réussie');
        if (responseData['data'] != null) {
          if (responseData['data']['token'] != null) {
            await saveToken(responseData['data']['token']);
          }
          if (responseData['data']['user'] != null) {
            await saveUser(responseData['data']['user']);
          }
        }
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la connexion');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ Déconnexion
  Future<Map<String, dynamic>> logout() async {
    try {
      final token = await getToken();
      print('📤 [API] Déconnexion...');
      final url = Uri.parse('$baseUrl/${_cleanEndpoint('logout')}');
      
      final response = await http.post(
        url,
        headers: _headers(token: token),
      ).timeout(const Duration(seconds: 10));

      print('📥 [API] Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        await deleteToken();
        await deleteUser();
        print('✅ [API] Déconnexion réussie');
      }

      return jsonDecode(response.body);
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ Récupérer le profil
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final token = await getToken();
      print('📤 [API] Récupération du profil...');
      final url = Uri.parse('$baseUrl/${_cleanEndpoint('user')}');
      
      final response = await http.get(
        url,
        headers: _headers(token: token),
      ).timeout(const Duration(seconds: 10));

      print('📥 [API] Status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        print('✅ [API] Profil récupéré');
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la récupération du profil');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ Mettre à jour le profil
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final token = await getToken();
      print('📤 [API] Mise à jour du profil...');
      final url = Uri.parse('$baseUrl/${_cleanEndpoint('profile')}');
      
      final response = await http.put(
        url,
        headers: _headers(token: token),
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      print('📥 [API] Status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        print('✅ [API] Profil mis à jour');
        if (responseData['data'] != null) {
          await saveUser(responseData['data']);
        }
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la mise à jour du profil');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ Changer le mot de passe
  Future<Map<String, dynamic>> changePassword(Map<String, dynamic> data) async {
    try {
      final token = await getToken();
      print('📤 [API] Changement de mot de passe...');
      final url = Uri.parse('$baseUrl/${_cleanEndpoint('profile/change-password')}');
      
      final response = await http.post(
        url,
        headers: _headers(token: token),
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      print('📥 [API] Status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        print('✅ [API] Mot de passe changé');
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors du changement de mot de passe');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ============================================
  // GENERIC CRUD METHODS (✅ CORRIGÉES)
  // ============================================

  // ✅ GET request - CORRIGÉ (sans double slash)
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final token = await getToken();
      
      // ✅ Nettoyer l'endpoint et construire l'URL
      final url = Uri.parse('$baseUrl/${_cleanEndpoint(endpoint)}');
      print('📤 [API] GET: $url');
      
      final response = await http.get(
        url,
        headers: _headers(token: token),
      ).timeout(const Duration(seconds: 15));

      print('📥 [API] Status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la récupération des données');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ POST request - CORRIGÉ
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final token = await getToken();
      
      final url = Uri.parse('$baseUrl/${_cleanEndpoint(endpoint)}');
      print('📤 [API] POST: $url');
      
      final response = await http.post(
        url,
        headers: _headers(token: token),
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 15));

      print('📥 [API] Status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de l\'envoi des données');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ PUT request - CORRIGÉ
  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    try {
      final token = await getToken();
      
      final url = Uri.parse('$baseUrl/${_cleanEndpoint(endpoint)}');
      print('📤 [API] PUT: $url');
      
      final response = await http.put(
        url,
        headers: _headers(token: token),
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 15));

      print('📥 [API] Status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la mise à jour');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ DELETE request - CORRIGÉ
  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final token = await getToken();
      
      final url = Uri.parse('$baseUrl/${_cleanEndpoint(endpoint)}');
      print('📤 [API] DELETE: $url');
      
      final response = await http.delete(
        url,
        headers: _headers(token: token),
      ).timeout(const Duration(seconds: 15));

      print('📥 [API] Status: ${response.statusCode}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isNotEmpty) {
          return jsonDecode(response.body);
        }
        return {'success': true, 'message': 'Supprimé avec succès'};
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(responseData['message'] ?? 'Erreur lors de la suppression');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ PATCH request - CORRIGÉ
  Future<Map<String, dynamic>> patch(String endpoint, Map<String, dynamic> data) async {
    try {
      final token = await getToken();
      
      final url = Uri.parse('$baseUrl/${_cleanEndpoint(endpoint)}');
      print('📤 [API] PATCH: $url');
      
      final response = await http.patch(
        url,
        headers: _headers(token: token),
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 15));

      print('📥 [API] Status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la mise à jour partielle');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ============================================
  // UPLOAD METHODS
  // ============================================

  // ✅ Upload de fichier
  Future<Map<String, dynamic>> uploadFile(String endpoint, String filePath, {Map<String, String>? fields}) async {
    try {
      final token = await getToken();
      print('📤 [API] Upload: $endpoint');
      print('📤 [API] Fichier: $filePath');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/${_cleanEndpoint(endpoint)}'),
      );

      // Ajouter le token
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Ajouter les champs
      if (fields != null) {
        request.fields.addAll(fields);
      }

      // Ajouter le fichier
      final file = await http.MultipartFile.fromPath('file', filePath);
      request.files.add(file);

      final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 [API] Status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de l\'upload');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ Upload multiple fichiers
  Future<Map<String, dynamic>> uploadMultipleFiles(String endpoint, List<String> filePaths) async {
    try {
      final token = await getToken();
      print('📤 [API] Upload multiple: $endpoint');
      print('📤 [API] Fichiers: ${filePaths.length}');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/${_cleanEndpoint(endpoint)}'),
      );

      // Ajouter le token
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Ajouter les fichiers
      for (var i = 0; i < filePaths.length; i++) {
        final file = await http.MultipartFile.fromPath('files[]', filePaths[i]);
        request.files.add(file);
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 [API] Status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de l\'upload multiple');
      }
    } catch (e) {
      print('❌ [API] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ============================================
  // UTILITY METHODS
  // ============================================

  // ✅ Vérifier si l'utilisateur est connecté
  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ✅ Récupérer le token avec vérification
  Future<String?> getValidToken() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    return token;
  }

  // ✅ Construire l'URL complète
  static String buildUrl(String endpoint) {
    return '$baseUrl/${_cleanEndpointStatic(endpoint)}';
  }

  // ✅ Version statique de cleanEndpoint pour les méthodes statiques
  static String _cleanEndpointStatic(String endpoint) {
    String clean = endpoint;
    if (clean.startsWith('/')) {
      clean = clean.substring(1);
    }
    if (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }

  // ✅ Obtenir l'URL de l'image
  static String getImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return 'http://192.168.1.75:8000/storage/$path';
  }
}