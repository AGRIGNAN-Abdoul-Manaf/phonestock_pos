import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BackupProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Map<String, dynamic>> _backups = [];
  Map<String, dynamic>? _stats;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Map<String, dynamic>> get backups => _backups;
  Map<String, dynamic>? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger la liste des sauvegardes
  Future<void> loadBackups() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('backup');
      
      if (response.containsKey('data')) {
        _backups = List<Map<String, dynamic>>.from(response['data'] ?? []);
        _error = null;
      } else {
        _backups = [];
        _error = 'Erreur lors du chargement des sauvegardes';
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      _backups = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger les statistiques
  Future<void> loadStats() async {
    try {
      final response = await _apiService.get('backup/stats');
      
      if (response.containsKey('data')) {
        _stats = response['data'];
        _error = null;
      } else {
        _stats = null;
      }
    } catch (e) {
      _stats = null;
      // Ne pas afficher d'erreur pour les stats
    } finally {
      notifyListeners();
    }
  }

  // Créer une sauvegarde
  Future<bool> createBackup() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('backup/create', {});
      
      if (response.containsKey('success') && response['success'] == true) {
        await loadBackups();
        await loadStats();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de la création';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Télécharger une sauvegarde
  Future<bool> downloadBackup(String filename) async {
    try {
      // Utiliser l'API de téléchargement
      final response = await _apiService.get('backup/download/$filename');
      
      if (response.containsKey('success') && response['success'] == true) {
        return true;
      } else {
        _error = response['message'] ?? 'Erreur de téléchargement';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    }
  }

  // Supprimer une sauvegarde
  Future<bool> deleteBackup(String filename) async {
    try {
      final response = await _apiService.delete('backup/$filename');
      
      if (response.containsKey('success') && response['success'] == true) {
        await loadBackups();
        await loadStats();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de la suppression';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    }
  }

  // Restaurer une sauvegarde
  Future<bool> restoreBackup(String filename) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('backup/restore/$filename', {});
      
      if (response.containsKey('success') && response['success'] == true) {
        await loadBackups();
        await loadStats();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors de la restauration';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Nettoyer les anciennes sauvegardes
  Future<bool> cleanupBackups() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('backup/cleanup', {});
      
      if (response.containsKey('success') && response['success'] == true) {
        await loadBackups();
        await loadStats();
        return true;
      } else {
        _error = response['message'] ?? 'Erreur lors du nettoyage';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Réinitialiser les données
  void reset() {
    _backups = [];
    _stats = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}