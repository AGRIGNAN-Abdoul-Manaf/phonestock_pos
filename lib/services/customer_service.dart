import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/customer.dart';
import 'api_service.dart';

class CustomerService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Liste des clients
  Future<Map<String, dynamic>> getCustomers({String? search, int? page}) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/customers');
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
        throw Exception(data['message'] ?? 'Erreur lors du chargement des clients');
      }
    } catch (e) {
      print('❌ [Customers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Créer un client
  Future<Customer> createCustomer(Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/customers'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return Customer.fromJson(responseData['data']);
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la création');
      }
    } catch (e) {
      print('❌ [Customers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Voir un client
  Future<Customer> getCustomer(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/customers/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Customer.fromJson(data['data']['customer']);
      } else {
        throw Exception(data['message'] ?? 'Client non trouvé');
      }
    } catch (e) {
      print('❌ [Customers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Modifier un client
  Future<Customer> updateCustomer(int id, Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.put(
        Uri.parse('$baseUrl/customers/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Customer.fromJson(responseData['data']);
      } else {
        throw Exception(responseData['message'] ?? 'Erreur lors de la mise à jour');
      }
    } catch (e) {
      print('❌ [Customers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Supprimer un client
  Future<void> deleteCustomer(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.delete(
        Uri.parse('$baseUrl/customers/$id'),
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
      print('❌ [Customers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Suppression multiple
  Future<Map<String, dynamic>> bulkDelete(List<int> ids) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/customers/bulk-delete'),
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
      print('❌ [Customers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Historique d'achats
  Future<Map<String, dynamic>> getPurchaseHistory(int customerId) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/customers/$customerId/purchase-history'),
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
      print('❌ [Customers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Rechercher des clients
  Future<List<Customer>> searchCustomers(String query) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/customers/search/$query'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Customer.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Customers] Erreur: $e');
      return [];
    }
  }

  // Statistiques clients
  Future<CustomerStats> getStats() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/customers/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return CustomerStats.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la récupération des statistiques');
      }
    } catch (e) {
      print('❌ [Customers] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Meilleurs clients
  Future<List<Customer>> getTopCustomers({int limit = 10}) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/customers/top?limit=$limit'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Customer.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Customers] Erreur: $e');
      return [];
    }
  }
}