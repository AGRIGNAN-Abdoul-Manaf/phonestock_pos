import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'api_service.dart';

class SaleService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Créer une vente POS
  Future<Map<String, dynamic>> createSale({
    required int? customerId,
    required List<Map<String, dynamic>> items,
    required String paymentMethod,
    double discount = 0,
    String? notes,
  }) async {
    try {
      final token = await _apiService.getToken();
      
      final body = {
        'customer_id': customerId,
        'items': items,
        'payment_method': paymentMethod,
        'discount': discount,
        'notes': notes,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/sales/pos'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la création de la vente');
      }
    } catch (e) {
      print('❌ [Sale] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Scanner un code-barres
  Future<Product> scanBarcode(String barcode) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/products/barcode/$barcode'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Product.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Produit non trouvé');
      }
    } catch (e) {
      print('❌ [Sale] Erreur scan: $e');
      throw Exception('Erreur de scan: ${e.toString()}');
    }
  }

  // Rechercher des produits pour le POS
  Future<List<Product>> searchProducts(String query) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/products/search/$query'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Product.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Sale] Erreur recherche: $e');
      return [];
    }
  }

  // Générer la facture (simulé)
  Future<String> generateInvoice(int saleId) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/sales/$saleId/invoice-pdf'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Erreur lors de la génération de la facture');
      }
    } catch (e) {
      print('❌ [Sale] Erreur facture: $e');
      return '';
    }
  }
}