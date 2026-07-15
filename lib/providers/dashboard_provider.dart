import 'package:flutter/material.dart';
import '../models/dashboard.dart';
import '../services/dashboard_service.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();
  
  bool _isLoading = false;
  bool _isLoadingActivities = false;
  bool _isLoadingNotifications = false;
  String? _error;
  
  DashboardStats? _stats;
  List<RecentActivity> _activities = [];
  NotificationResponse? _notifications;

  bool get isLoading => _isLoading;
  bool get isLoadingActivities => _isLoadingActivities;
  bool get isLoadingNotifications => _isLoadingNotifications;
  String? get error => _error;
  DashboardStats? get stats => _stats;
  List<RecentActivity> get activities => _activities;
  NotificationResponse? get notifications => _notifications;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _stats = await _dashboardService.getStats();
    } catch (e) {
      _error = e.toString();
      print('❌ [Dashboard] Erreur: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadActivities() async {
    _isLoadingActivities = true;
    notifyListeners();

    try {
      _activities = await _dashboardService.getRecentActivities();
    } catch (e) {
      print('❌ [Dashboard] Erreur activités: $e');
    } finally {
      _isLoadingActivities = false;
      notifyListeners();
    }
  }

  Future<void> loadNotifications() async {
    _isLoadingNotifications = true;
    notifyListeners();

    try {
      _notifications = await _dashboardService.getNotifications();
    } catch (e) {
      print('❌ [Dashboard] Erreur notifications: $e');
    } finally {
      _isLoadingNotifications = false;
      notifyListeners();
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([
      loadDashboard(),
      loadActivities(),
      loadNotifications(),
    ]);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}