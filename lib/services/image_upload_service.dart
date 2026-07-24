import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'api_service.dart';

class ImageUploadService {
  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();
  
  // ✅ URL de base
  static const String baseUrl = 'http://192.168.1.75:8000/api';

  // ✅ Choisir une image depuis la galerie (compatible web)
  Future<dynamic> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      
      if (image != null) {
        if (kIsWeb) {
          return image;
        } else {
          return File(image.path);
        }
      }
      return null;
    } catch (e) {
      print('❌ Erreur sélection image: $e');
      return null;
    }
  }

  // ✅ Choisir une image depuis la caméra (compatible web)
  Future<dynamic> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      
      if (image != null) {
        if (kIsWeb) {
          return image;
        } else {
          return File(image.path);
        }
      }
      return null;
    } catch (e) {
      print('❌ Erreur photo: $e');
      return null;
    }
  }

  // ✅ Upload de fichier (compatible Web + Mobile)
  Future<Map<String, dynamic>> uploadFile(String endpoint, dynamic file, {Map<String, String>? fields}) async {
    try {
      final token = await _apiService.getToken();
      print('📤 [Upload] Upload: $endpoint');
      print('📤 [Upload] Type de fichier: ${file.runtimeType}');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/$endpoint'),
      );

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      if (fields != null) {
        request.fields.addAll(fields);
      }

      // ✅ Ajouter le fichier selon le type
      if (kIsWeb) {
        // ✅ Pour le web : utiliser XFile
        if (file is XFile) {
          final bytes = await file.readAsBytes();
          final multipartFile = http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: file.name,
          );
          request.files.add(multipartFile);
          print('✅ [Upload] Fichier web ajouté: ${file.name} (${bytes.length} bytes)');
        } else if (file is File) {
          final bytes = await file.readAsBytes();
          final multipartFile = http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: file.path.split('/').last,
          );
          request.files.add(multipartFile);
          print('✅ [Upload] Fichier web ajouté: ${file.path.split('/').last} (${bytes.length} bytes)');
        } else {
          throw Exception('Format de fichier non supporté sur web: ${file.runtimeType}');
        }
      } else {
        // ✅ Pour mobile : utiliser File
        if (file is File) {
          final multipartFile = await http.MultipartFile.fromPath('file', file.path);
          request.files.add(multipartFile);
          print('✅ [Upload] Fichier mobile ajouté: ${file.path}');
        } else if (file is XFile) {
          final File fileObj = File(file.path);
          final multipartFile = await http.MultipartFile.fromPath('file', fileObj.path);
          request.files.add(multipartFile);
          print('✅ [Upload] Fichier mobile ajouté: ${fileObj.path}');
        } else {
          throw Exception('Format de fichier non supporté sur mobile: ${file.runtimeType}');
        }
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 [Upload] Status: ${response.statusCode}');
      print('📥 [Upload] Body: ${response.body}');
      
      final responseData = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de l\'upload');
      }
    } catch (e) {
      print('❌ [Upload] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ Upload avec bytes (pour web)
  Future<Map<String, dynamic>> uploadBytes(String endpoint, List<int> bytes, String filename, {Map<String, String>? fields}) async {
    try {
      final token = await _apiService.getToken();
      print('📤 [Upload] Upload bytes: $endpoint');
      print('📤 [Upload] Fichier: $filename');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/$endpoint'),
      );

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      if (fields != null) {
        request.fields.addAll(fields);
      }

      final file = http.MultipartFile.fromBytes('file', bytes, filename: filename);
      request.files.add(file);
      print('✅ [Upload] Bytes ajoutés: $filename (${bytes.length} bytes)');

      final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 [Upload] Status: ${response.statusCode}');
      print('📥 [Upload] Body: ${response.body}');
      
      final responseData = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de l\'upload');
      }
    } catch (e) {
      print('❌ [Upload] Exception: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // ✅ Supprimer une image
  Future<bool> deleteImage(String imagePath) async {
    try {
      final token = await _apiService.getToken();
      final response = await http.delete(
        Uri.parse('$baseUrl/profile/delete-photo'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('❌ Erreur suppression image: $e');
      return false;
    }
  }
}