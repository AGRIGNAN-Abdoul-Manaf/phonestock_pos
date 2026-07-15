import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/repair.dart';
import 'api_service.dart';

class RepairService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Liste des réparations
  Future<Map<String, dynamic>> getRepairs({
    String? search,
    String? status,
    int? customerId,
    int? page,
  }) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/repairs');
      var queryParams = <String, String>{};
      
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (customerId != null) queryParams['customer_id'] = customerId.toString();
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
        throw Exception(data['message'] ?? 'Erreur lors du chargement des réparations');
      }
    } catch (e) {
      print('❌ [Repairs] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Créer une réparation
  Future<Repair> createRepair(Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/repairs'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return Repair.fromJson(responseData['data']);
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la création');
      }
    } catch (e) {
      print('❌ [Repairs] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Voir une réparation
  Future<Repair> getRepair(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/repairs/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Repair.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Réparation non trouvée');
      }
    } catch (e) {
      print('❌ [Repairs] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Mettre à jour une réparation
  Future<Repair> updateRepair(int id, Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.put(
        Uri.parse('$baseUrl/repairs/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Repair.fromJson(responseData['data']);
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la mise à jour');
      }
    } catch (e) {
      print('❌ [Repairs] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Mettre à jour le statut
  Future<Repair> updateStatus(int id, String status) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/repairs/$id/update-status'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': status}),
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Repair.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la mise à jour du statut');
      }
    } catch (e) {
      print('❌ [Repairs] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Assigner un technicien
  Future<Repair> assignTechnician(int id, int technicianId) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/repairs/$id/assign-technician'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'technician_id': technicianId}),
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Repair.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de l\'assignation');
      }
    } catch (e) {
      print('❌ [Repairs] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Supprimer une réparation
  Future<void> deleteRepair(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.delete(
        Uri.parse('$baseUrl/repairs/$id'),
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
      print('❌ [Repairs] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Rechercher
  Future<List<Repair>> searchRepairs(String query) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/repairs/search/$query'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Repair.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Repairs] Erreur: $e');
      return [];
    }
  }

  // Par statut
  Future<List<Repair>> getByStatus(String status) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/repairs/status/$status'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Repair.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Repairs] Erreur: $e');
      return [];
    }
  }

  // Statistiques
  Future<RepairStats> getStats() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/repairs/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return RepairStats.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la récupération des statistiques');
      }
    } catch (e) {
      print('❌ [Repairs] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }
}