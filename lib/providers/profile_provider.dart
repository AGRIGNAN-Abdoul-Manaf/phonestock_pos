import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import '../models/profile.dart';
import '../services/profile_service.dart';
import '../services/image_upload_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();
  final ImageUploadService _uploadService = ImageUploadService(); // ✅ Directement initialisé
  
  Profile? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;

  Profile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;

  // Charger le profil
  Future<bool> loadProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _profile = await _profileService.getProfile();
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [Profile] loadProfile error: $e');
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mettre à jour le profil
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      _profile = await _profileService.updateProfile(data);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [Profile] updateProfile error: $e');
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // ✅ Upload photo de profil SIMPLIFIÉ
  Future<bool> uploadProfilePhoto(dynamic imageFile) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      print('📤 [Profile] Upload photo: ${imageFile.runtimeType}');
      
      // ✅ Tester d'abord si le service fonctionne
      if (_uploadService == null) {
        throw Exception('Service d\'upload non disponible');
      }
      
      Map<String, dynamic> result;
      
      if (kIsWeb) {
        // ✅ Pour le web : utiliser XFile
        if (imageFile is XFile) {
          final bytes = await imageFile.readAsBytes();
          result = await _uploadService.uploadBytes(
            'profile/upload-photo',
            bytes,
            imageFile.name,
          );
        } else {
          throw Exception('Format d\'image non supporté sur web');
        }
      } else {
        // ✅ Pour mobile : utiliser File
        if (imageFile is File) {
          result = await _uploadService.uploadFile('profile/upload-photo', imageFile);
        } else if (imageFile is XFile) {
          final file = File(imageFile.path);
          result = await _uploadService.uploadFile('profile/upload-photo', file);
        } else {
          throw Exception('Format d\'image non supporté sur mobile');
        }
      }
      
      if (result.containsKey('data')) {
        final userData = result['data'] ?? result;
        _profile = Profile.fromJson(userData);
        _error = null;
        print('✅ [Profile] Photo uploadée avec succès');
        notifyListeners();
        return true;
      } else {
        _error = result['message'] ?? 'Erreur lors de l\'upload';
        print('❌ [Profile] Erreur upload: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('❌ [Profile] uploadProfilePhoto error: $e');
      _error = 'Erreur de connexion: ${e.toString()}';
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // Changer le mot de passe
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await _profileService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [Profile] changePassword error: $e');
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // Supprimer le compte
  Future<bool> deleteAccount(String password) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await _profileService.deleteAccount(password);
      _profile = null;
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ [Profile] deleteAccount error: $e');
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // ✅ Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ✅ Réinitialiser
  void reset() {
    _profile = null;
    _isLoading = false;
    _isSaving = false;
    _error = null;
    notifyListeners();
  }
}