import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/profile.dart';
import 'api_service.dart';

class ProfileService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Récupérer le profil
  Future<Profile> getProfile() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Profile.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement du profil');
      }
    } catch (e) {
      print('❌ [Profile] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Mettre à jour le profil
  Future<Profile> updateProfile(Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Profile.fromJson(responseData['data']);
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la mise à jour');
      }
    } catch (e) {
      print('❌ [Profile] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Upload photo de profil
  Future<Profile> uploadProfilePhoto(File imageFile) async {
    try {
      final token = await _apiService.getToken();
      
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/profile'),
      );
      
      request.headers['Authorization'] = 'Bearer $token';
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'profile_photo',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Profile.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de l\'upload');
      }
    } catch (e) {
      print('❌ [Profile] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Changer le mot de passe
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      final token = await _apiService.getToken();
      
      final body = {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/profile/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du changement de mot de passe');
      }
    } catch (e) {
      print('❌ [Profile] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Supprimer le compte
  Future<Map<String, dynamic>> deleteAccount(String password) async {
    try {
      final token = await _apiService.getToken();
      
      final body = {'password': password};

      final response = await http.delete(
        Uri.parse('$baseUrl/profile/delete-account'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la suppression du compte');
      }
    } catch (e) {
      print('❌ [Profile] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }
}