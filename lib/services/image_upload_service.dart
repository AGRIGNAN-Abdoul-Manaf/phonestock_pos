import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

class ImageUploadService {
  final ImagePicker _picker = ImagePicker();

  // Choisir une image depuis la galerie
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('❌ Erreur sélection image: $e');
      return null;
    }
  }

  // Choisir une image depuis la caméra
  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('❌ Erreur photo: $e');
      return null;
    }
  }

  // Upload d'image (pour web)
  Future<String?> uploadImageWeb(File imageFile) async {
    try {
      // Pour le web, on retourne juste le chemin local
      // Le serveur Laravel gère l'upload
      return imageFile.path;
    } catch (e) {
      print('❌ Erreur upload web: $e');
      return null;
    }
  }

  // Supprimer une image
  Future<bool> deleteImage(String imagePath) async {
    try {
      // TODO: Appeler l'API pour supprimer l'image
      return true;
    } catch (e) {
      print('❌ Erreur suppression image: $e');
      return false;
    }
  }
}