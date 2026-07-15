import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock.dart';
import 'api_service.dart';

class StockService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // État du stock
  Future<Map<String, dynamic>> getStock({
    String? search,
    String? stockStatus,
    int? categoryId,
    int? brandId,
    int? page,
  }) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/stock');
      var queryParams = <String, String>{};
      
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (stockStatus != null && stockStatus.isNotEmpty) queryParams['stock_status'] = stockStatus;
      if (categoryId != null) queryParams['category_id'] = categoryId.toString();
      if (brandId != null) queryParams['brand_id'] = brandId.toString();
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
        throw Exception(data['message'] ?? 'Erreur lors du chargement du stock');
      }
    } catch (e) {
      print('❌ [Stock] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Statistiques stock
  Future<StockStats> getStats() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/stock/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return StockStats.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement des statistiques');
      }
    } catch (e) {
      print('❌ [Stock] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Mouvements de stock
  Future<Map<String, dynamic>> getMovements({
    int? productId,
    String? type,
    String? dateFrom,
    String? dateTo,
    int? page,
  }) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/stock/movements');
      var queryParams = <String, String>{};
      
      if (productId != null) queryParams['product_id'] = productId.toString();
      if (type != null && type.isNotEmpty) queryParams['type'] = type;
      if (dateFrom != null && dateFrom.isNotEmpty) queryParams['date_from'] = dateFrom;
      if (dateTo != null && dateTo.isNotEmpty) queryParams['date_to'] = dateTo;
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
        throw Exception(data['message'] ?? 'Erreur lors du chargement des mouvements');
      }
    } catch (e) {
      print('❌ [Stock] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Approvisionnement
  Future<Map<String, dynamic>> restock({
    required int productId,
    required int quantity,
    int? supplierId,
    String? notes,
  }) async {
    try {
      final token = await _apiService.getToken();
      
      final body = {
        'product_id': productId,
        'quantity': quantity,
        if (supplierId != null) 'supplier_id': supplierId,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/stock/restock'),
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
        throw Exception(data['message'] ?? 'Erreur lors de l\'approvisionnement');
      }
    } catch (e) {
      print('❌ [Stock] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Ajustement stock
  Future<Map<String, dynamic>> adjustStock({
    required int productId,
    required int quantity,
    required String type,
    String? notes,
  }) async {
    try {
      final token = await _apiService.getToken();
      
      final body = {
        'product_id': productId,
        'quantity': quantity,
        'type': type,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/stock/adjust'),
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
        throw Exception(data['message'] ?? 'Erreur lors de l\'ajustement du stock');
      }
    } catch (e) {
      print('❌ [Stock] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Produits en stock faible
  Future<List<StockProduct>> getLowStock() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/stock/low-stock'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => StockProduct.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Stock] Erreur: $e');
      return [];
    }
  }

  // Produits en rupture
  Future<List<StockProduct>> getOutOfStock() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/stock/out-of-stock'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => StockProduct.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Stock] Erreur: $e');
      return [];
    }
  }
}