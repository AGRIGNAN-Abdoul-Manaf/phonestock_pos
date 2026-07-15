import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/supplier.dart';
import 'api_service.dart';

class SupplierService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Liste des fournisseurs
  Future<Map<String, dynamic>> getSuppliers({String? search, int? page}) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/suppliers');
      var queryParams = <String, String>{};
      
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (page != null) {
        queryParams['page'] = page.toString();
      }
      
      if (queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement des fournisseurs');
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Créer un fournisseur
  Future<Supplier> createSupplier(Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/suppliers'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return Supplier.fromJson(responseData['data']);
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la création');
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Voir un fournisseur
  Future<Map<String, dynamic>> getSupplier(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/suppliers/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Fournisseur non trouvé');
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Modifier un fournisseur
  Future<Supplier> updateSupplier(int id, Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.put(
        Uri.parse('$baseUrl/suppliers/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Supplier.fromJson(responseData['data']);
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la mise à jour');
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Supprimer un fournisseur
  Future<void> deleteSupplier(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.delete(
        Uri.parse('$baseUrl/suppliers/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Erreur lors de la suppression');
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Historique des livraisons
  Future<Map<String, dynamic>> getDeliveryHistory(int supplierId) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/suppliers/$supplierId/delivery-history'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la récupération de l\'historique');
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Rechercher des fournisseurs
  Future<List<Supplier>> searchSuppliers(String query) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/suppliers/search/$query'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Supplier.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      return [];
    }
  }

  // Statistiques des fournisseurs
  Future<SupplierStats> getStats() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/suppliers/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return SupplierStats.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la récupération des statistiques');
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Toggle status
  Future<Supplier> toggleStatus(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/suppliers/$id/toggle-status'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Supplier.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du changement de statut');
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Suppression multiple
  Future<Map<String, dynamic>> bulkDelete(List<int> ids) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/suppliers/bulk-delete'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'ids': ids}),
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la suppression multiple');
      }
    } catch (e) {
      print('❌ [Suppliers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }
}