import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/warranty.dart';
import 'api_service.dart';

class WarrantyService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Liste des garanties
  Future<Map<String, dynamic>> getWarranties({
    String? search,
    String? status,
    int? customerId,
    int? productId,
    int? page,
  }) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/warranties');
      var queryParams = <String, String>{};
      
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (customerId != null) queryParams['customer_id'] = customerId.toString();
      if (productId != null) queryParams['product_id'] = productId.toString();
      if (page != null) queryParams['page'] = page.toString();
      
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
        throw Exception(data['message'] ?? 'Erreur lors du chargement des garanties');
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Créer une garantie
  Future<Warranty> createWarranty(Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/warranties'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return Warranty.fromJson(responseData['data']);
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la création');
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Voir une garantie
  Future<Warranty> getWarranty(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/warranties/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Warranty.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Garantie non trouvée');
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Mettre à jour une garantie
  Future<Warranty> updateWarranty(int id, Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.put(
        Uri.parse('$baseUrl/warranties/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Warranty.fromJson(responseData['data']);
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la mise à jour');
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Supprimer une garantie
  Future<void> deleteWarranty(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.delete(
        Uri.parse('$baseUrl/warranties/$id'),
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
      print('❌ [Warranties] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Garanties actives
  Future<List<Warranty>> getActive() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/warranties/active'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Warranty.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      return [];
    }
  }

  // Garanties expirées
  Future<List<Warranty>> getExpired() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/warranties/expired'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Warranty.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      return [];
    }
  }

  // Garanties proches expiration
  Future<List<Warranty>> getExpiringSoon() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/warranties/expiring-soon'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Warranty.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      return [];
    }
  }

  // Réclamer une garantie
  Future<Warranty> claimWarranty(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/warranties/$id/claim'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Warranty.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la réclamation');
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Statistiques
  Future<WarrantyStats> getStats() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/warranties/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return WarrantyStats.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la récupération des statistiques');
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Garanties par produit
  Future<Map<String, dynamic>> getByProduct(int productId) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/warranties/product/$productId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la récupération des garanties');
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Garanties par client
  Future<Map<String, dynamic>> getByCustomer(int customerId) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/warranties/customer/$customerId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la récupération des garanties');
      }
    } catch (e) {
      print('❌ [Warranties] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }
}