import 'package:flutter/material.dart';
import '../models/notification.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  
  List<NotificationItem> _notifications = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  String _typeFilter = '';
  bool _showUnreadOnly = false;
  NotificationStats? _stats;
  int _unreadCount = 0;

  List<NotificationItem> get notifications => _notifications;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  String get typeFilter => _typeFilter;
  bool get showUnreadOnly => _showUnreadOnly;
  NotificationStats? get stats => _stats;
  int get unreadCount => _unreadCount;

  // Charger les notifications
  Future<void> loadNotifications({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _notifications.clear();
      _hasMore = true;
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _notificationService.getNotifications(
        type: _typeFilter.isNotEmpty ? _typeFilter : null,
        unread: _showUnreadOnly,
        page: _currentPage,
      );
      
      final data = response['data'];
      final notifications = (data['data'] as List)
          .map((e) => NotificationItem.fromJson(e))
          .toList();
      
      if (refresh) {
        _notifications = notifications;
      } else {
        _notifications.addAll(notifications);
      }
      
      _currentPage = data['current_page'] ?? 1;
      _totalPages = data['last_page'] ?? 1;
      _hasMore = _currentPage < _totalPages;
      _unreadCount = response['unread_count'] ?? 0;
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger plus
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;
    
    _isLoadingMore = true;
    notifyListeners();

    try {
      _currentPage++;
      final response = await _notificationService.getNotifications(
        type: _typeFilter.isNotEmpty ? _typeFilter : null,
        unread: _showUnreadOnly,
        page: _currentPage,
      );
      
      final data = response['data'];
      final notifications = (data['data'] as List)
          .map((e) => NotificationItem.fromJson(e))
          .toList();
      
      _notifications.addAll(notifications);
      _currentPage = data['current_page'] ?? 1;
      _totalPages = data['last_page'] ?? 1;
      _hasMore = _currentPage < _totalPages;
      _unreadCount = response['unread_count'] ?? 0;
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Charger les statistiques
  Future<void> loadStats() async {
    try {
      _stats = await _notificationService.getStats();
      notifyListeners();
    } catch (e) {
      print('❌ [Notifications] Erreur stats: $e');
    }
  }

  // Marquer comme lue
  Future<bool> markAsRead(int id) async {
    try {
      final notification = await _notificationService.markAsRead(id);
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = notification;
        _unreadCount = _notifications.where((n) => !n.isRead).length;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Tout marquer comme lu
  Future<bool> markAllAsRead() async {
    try {
      final result = await _notificationService.markAllAsRead();
      if (result['success'] == true) {
        _notifications = _notifications.map((n) {
          return NotificationItem(
            id: n.id,
            userId: n.userId,
            title: n.title,
            message: n.message,
            type: n.type,
            isRead: true,
            data: n.data,
            link: n.link,
            icon: n.icon,
            color: n.color,
            typeLabel: n.typeLabel,
            timeAgo: n.timeAgo,
            createdAt: n.createdAt,
            updatedAt: n.updatedAt,
          );
        }).toList();
        _unreadCount = 0;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Supprimer une notification
  Future<bool> deleteNotification(int id) async {
    try {
      await _notificationService.deleteNotification(id);
      _notifications.removeWhere((n) => n.id == id);
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Suppression multiple
  Future<Map<String, dynamic>> bulkDelete(List<int> ids) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _notificationService.bulkDelete(ids);
      _notifications.removeWhere((n) => ids.contains(n.id));
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      _error = null;
      notifyListeners();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Filtres
  void setTypeFilter(String type) {
    _typeFilter = type;
    _currentPage = 1;
    _notifications.clear();
    _hasMore = true;
    loadNotifications(refresh: true);
  }

  void toggleUnreadOnly() {
    _showUnreadOnly = !_showUnreadOnly;
    _currentPage = 1;
    _notifications.clear();
    _hasMore = true;
    loadNotifications(refresh: true);
  }

  void clearFilters() {
    _typeFilter = '';
    _showUnreadOnly = false;
    _currentPage = 1;
    _notifications.clear();
    _hasMore = true;
    loadNotifications(refresh: true);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}