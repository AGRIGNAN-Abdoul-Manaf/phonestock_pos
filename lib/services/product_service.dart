import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/category.dart';
import 'api_service.dart';

class ProductService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://localhost:8000/api';

  // ✅ AJOUT : Récupérer un produit par son ID
  Future<Product> getProductById(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/products/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Product.fromJson(data['data']);
      } else if (response.statusCode == 404) {
        throw Exception('Produit non trouvé');
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement du produit');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Récupérer les produits avec filtres
  Future<ProductResponse> getProducts([ProductFilters? filters]) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/products');
      
      if (filters != null) {
        final params = filters.toQueryParams();
        uri = uri.replace(queryParameters: params.map((key, value) => MapEntry(key, value.toString())));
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
        return ProductResponse.fromJson(data);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement des produits');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Créer un produit
  Future<Product> createProduct(Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 201) {
        return Product.fromJson(responseData['data']);
      } else {
        String errorMessage = responseData['message'] ?? 'Erreur lors de la création';
        if (responseData['errors'] != null) {
          final errors = responseData['errors'] as Map;
          List<String> errorList = [];
          errors.forEach((key, value) {
            if (value is List) {
              errorList.add('$key: ${value.join(', ')}');
            } else {
              errorList.add('$key: $value');
            }
          });
          errorMessage = errorList.join('\n');
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Récupérer un produit (alias de getProductById)
  Future<Product> getProduct(int id) async {
    return getProductById(id);
  }

  // Mettre à jour un produit
  Future<Product> updateProduct(int id, Map<String, dynamic> data) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.put(
        Uri.parse('$baseUrl/products/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Product.fromJson(responseData['data']);
      } else {
        String errorMessage = responseData['message'] ?? 'Erreur lors de la mise à jour';
        if (responseData['errors'] != null) {
          final errors = responseData['errors'] as Map;
          List<String> errorList = [];
          errors.forEach((key, value) {
            if (value is List) {
              errorList.add('$key: ${value.join(', ')}');
            } else {
              errorList.add('$key: $value');
            }
          });
          errorMessage = errorList.join('\n');
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Supprimer un produit
  Future<void> deleteProduct(int id) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.delete(
        Uri.parse('$baseUrl/products/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200 && response.statusCode != 204) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Erreur lors de la suppression');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Rechercher des produits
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
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Product.fromJson(e)).toList();
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la recherche');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Trouver par code-barres
  Future<Product> findByBarcode(String barcode) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/products/barcode/$barcode'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return Product.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Produit non trouvé');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Produits en stock faible
  Future<List<Product>> getLowStockProducts() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/products/low-stock'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Product.fromJson(e)).toList();
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Produits en rupture
  Future<List<Product>> getOutOfStockProducts() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/products/out-of-stock'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => Product.fromJson(e)).toList();
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Mettre à jour le stock
  Future<Map<String, dynamic>> updateStock(int id, int quantity, String type, {String? notes}) async {
    try {
      final token = await _apiService.getToken();
      
      final body = {
        'stock_quantity': quantity,
        'type': type,
        if (notes != null) 'notes': notes,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/products/$id/update-stock'),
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
        throw Exception(data['message'] ?? 'Erreur lors de la mise à jour du stock');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Upload d'image
  Future<String?> uploadImage(File imageFile) async {
    try {
      final token = await _apiService.getToken();
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/products/upload-image'),
      );
      
      request.headers['Authorization'] = 'Bearer $token';
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
        ),
      );
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data']['path'];
      } else {
        throw Exception('Erreur lors de l\'upload');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Upload de plusieurs images
  Future<List<String>> uploadMultipleImages(List<File> imageFiles) async {
    try {
      final token = await _apiService.getToken();
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/products/upload-images'),
      );
      
      request.headers['Authorization'] = 'Bearer $token';
      
      for (var imageFile in imageFiles) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'images[]',
            imageFile.path,
          ),
        );
      }
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<String>.from(data['data']['images']);
      } else {
        throw Exception('Erreur lors de l\'upload');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Exporter les produits en CSV
  Future<String> exportProducts() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/products/export'),
        headers: {
          'Content-Type': 'text/csv',
          'Accept': 'text/csv',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Erreur lors de l\'export');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Récupérer les catégories
  Future<List<Category>> getCategories() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        final categoriesData = data['data']['data'] as List? ?? [];
        return categoriesData.map((e) => Category.fromJson(e)).toList();
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement des catégories');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Récupérer les marques
  Future<List<Brand>> getBrands() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/brands'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        final brandsData = data['data']['data'] as List? ?? [];
        return brandsData.map((e) => Brand.fromJson(e)).toList();
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement des marques');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }
}