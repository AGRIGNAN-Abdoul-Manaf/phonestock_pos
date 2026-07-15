import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dashboard.dart';
import 'api_service.dart';

class DashboardService {
  final ApiService _apiService = ApiService();
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  Future<DashboardStats> getStats() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return DashboardStats.fromJson(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Erreur lors du chargement du dashboard');
        }
      } else {
        throw Exception('Erreur serveur: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [Dashboard] Erreur: $e');
      throw Exception('Erreur de connexion: ${e.toString()}');
    }
  }

  Future<List<RecentActivity>> getRecentActivities({int limit = 10}) async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard/recent-activities?limit=$limit'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return (data['data'] as List)
              .map((e) => RecentActivity.fromJson(e))
              .toList();
        } else {
          return [];
        }
      } else {
        return [];
      }
    } catch (e) {
      print('❌ [Dashboard] Erreur activités: $e');
      return [];
    }
  }

  Future<NotificationResponse> getNotifications() async {
    try {
      final token = await _apiService.getToken();
      
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard/notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return NotificationResponse.fromJson(data['data']);
        } else {
          return NotificationResponse(unreadCount: 0, notifications: []);
        }
      } else {
        return NotificationResponse(unreadCount: 0, notifications: []);
      }
    } catch (e) {
      print('❌ [Dashboard] Erreur notifications: $e');
      return NotificationResponse(unreadCount: 0, notifications: []);
    }
  }
}