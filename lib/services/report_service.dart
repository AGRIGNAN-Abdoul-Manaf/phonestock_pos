import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/report.dart';
import 'api_service.dart';

class ReportService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Rapport journalier
  Future<DailyReport> getDailyReport({String? date}) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/reports/daily');
      if (date != null && date.isNotEmpty) {
        uri = uri.replace(queryParameters: {'date': date});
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
        return DailyReport.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement du rapport');
      }
    } catch (e) {
      print('❌ [Report] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Rapport hebdomadaire
  Future<WeeklyReport> getWeeklyReport({String? startDate}) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/reports/weekly');
      if (startDate != null && startDate.isNotEmpty) {
        uri = uri.replace(queryParameters: {'start_date': startDate});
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
        return WeeklyReport.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement du rapport');
      }
    } catch (e) {
      print('❌ [Report] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Rapport mensuel
  Future<MonthlyReport> getMonthlyReport({int? month, int? year}) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/reports/monthly');
      var queryParams = <String, String>{};
      if (month != null) queryParams['month'] = month.toString();
      if (year != null) queryParams['year'] = year.toString();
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
        return MonthlyReport.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement du rapport');
      }
    } catch (e) {
      print('❌ [Report] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Rapport annuel
  Future<YearlyReport> getYearlyReport({int? year}) async {
    try {
      final token = await _apiService.getToken();
      
      var uri = Uri.parse('$baseUrl/reports/yearly');
      if (year != null) {
        uri = uri.replace(queryParameters: {'year': year.toString()});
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
        return YearlyReport.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors du chargement du rapport');
      }
    } catch (e) {
      print('❌ [Report] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Meilleurs produits
  Future<List<TopProduct>> getBestSellers({String period = 'month'}) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/reports/best-sellers?period=$period'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => TopProduct.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Report] Erreur: $e');
      return [];
    }
  }

  // Moins vendus
  Future<List<TopProduct>> getWorstSellers({String period = 'month'}) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/reports/worst-sellers?period=$period'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['data'] as List).map((e) => TopProduct.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Report] Erreur: $e');
      return [];
    }
  }

  // Analyse des profits
  Future<ProfitAnalysis> getProfitAnalysis({String period = 'month'}) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/reports/profit-analysis?period=$period'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return ProfitAnalysis.fromJson(data);
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de l\'analyse des profits');
      }
    } catch (e) {
      print('❌ [Report] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Export PDF
  Future<Map<String, dynamic>> exportPDF() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/reports/export/pdf'),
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
        throw Exception(data['message'] ?? 'Erreur lors de l\'export PDF');
      }
    } catch (e) {
      print('❌ [Report] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  // Export Excel
  Future<Map<String, dynamic>> exportExcel() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.post(
        Uri.parse('$baseUrl/reports/export/excel'),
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
        throw Exception(data['message'] ?? 'Erreur lors de l\'export Excel');
      }
    } catch (e) {
      print('❌ [Report] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }
}