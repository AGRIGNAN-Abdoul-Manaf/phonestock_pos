import 'package:flutter/material.dart';
import '../models/report.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _reportService = ReportService();
  
  bool _isLoading = false;
  String? _error;
  String _selectedPeriod = 'month';
  
  DailyReport? _dailyReport;
  WeeklyReport? _weeklyReport;
  MonthlyReport? _monthlyReport;
  YearlyReport? _yearlyReport;
  List<TopProduct> _bestSellers = [];
  List<TopProduct> _worstSellers = [];
  ProfitAnalysis? _profitAnalysis;
  Map<String, dynamic>? _exportResult;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedPeriod => _selectedPeriod;
  DailyReport? get dailyReport => _dailyReport;
  WeeklyReport? get weeklyReport => _weeklyReport;
  MonthlyReport? get monthlyReport => _monthlyReport;
  YearlyReport? get yearlyReport => _yearlyReport;
  List<TopProduct> get bestSellers => _bestSellers;
  List<TopProduct> get worstSellers => _worstSellers;
  ProfitAnalysis? get profitAnalysis => _profitAnalysis;
  Map<String, dynamic>? get exportResult => _exportResult;

  void setPeriod(String period) {
    _selectedPeriod = period;
    notifyListeners();
  }

  // Charger rapport journalier
  Future<void> loadDailyReport({String? date}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final dynamic response = await _reportService.getDailyReport(date: date);
      if (response is DailyReport) {
        _dailyReport = response;
      } else if (response is Map<String, dynamic>) {
        _dailyReport = DailyReport.fromJson(response);
      } else if (response is List) {
        _dailyReport = DailyReport(
          date: DateTime.now().toString().substring(0, 10),
          totalSales: 0,
          totalRevenue: 0,
          totalTax: 0,
          totalDiscount: 0,
          averageSale: 0,
          paymentMethods: {},
          topProducts: [],
          salesByHour: {},
        );
      } else {
        _dailyReport = null;
        _error = 'Format de données invalide';
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [Report] Erreur loadDailyReport: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger rapport hebdomadaire
  Future<void> loadWeeklyReport({String? startDate}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _reportService.getWeeklyReport(startDate: startDate);
      if (response is Map<String, dynamic>) {
        _weeklyReport = WeeklyReport.fromJson(response as Map<String, dynamic>);
      } else if (response is WeeklyReport) {
        // service already returned a WeeklyReport instance
        _weeklyReport = response;
      } else if (response is List) {
        _weeklyReport = WeeklyReport(
          startDate: DateTime.now().toString().substring(0, 10),
          endDate: DateTime.now().toString().substring(0, 10),
          totalSales: 0,
          totalRevenue: 0,
          totalTax: 0,
          totalDiscount: 0,
          averageDaily: 0,
          dailyBreakdown: {},
          topProducts: [],
          paymentMethods: {},
        );
      } else {
        _weeklyReport = null;
        _error = 'Format de données invalide';
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [Report] Erreur loadWeeklyReport: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger rapport mensuel
  Future<void> loadMonthlyReport({int? month, int? year}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final dynamic response = await _reportService.getMonthlyReport(month: month, year: year);
      if (response is MonthlyReport) {
        _monthlyReport = response;
      } else if (response is Map<String, dynamic>) {
        _monthlyReport = MonthlyReport.fromJson(response as Map<String, dynamic>);
      } else if (response is List) {
        _monthlyReport = MonthlyReport(
          month: '${year ?? DateTime.now().year}-${month ?? DateTime.now().month}',
          startDate: DateTime.now().toString().substring(0, 10),
          endDate: DateTime.now().toString().substring(0, 10),
          totalSales: 0,
          totalRevenue: 0,
          totalTax: 0,
          totalDiscount: 0,
          averageDaily: 0,
          dailyBreakdown: {},
          topProducts: [],
          topCustomers: [],
          paymentMethods: {},
        );
      } else {
        _monthlyReport = null;
        _error = 'Format de données invalide';
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [Report] Erreur loadMonthlyReport: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger rapport annuel
  Future<void> loadYearlyReport({int? year}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _reportService.getYearlyReport(year: year);
      if (response is Map<String, dynamic>) {
        _yearlyReport = YearlyReport.fromJson(response as Map<String, dynamic>);
      } else if (response is List) {
        _yearlyReport = YearlyReport(
          year: year ?? DateTime.now().year,
          totalSales: 0,
          totalRevenue: 0,
          totalTax: 0,
          totalDiscount: 0,
          monthlyBreakdown: {},
          quarterlyBreakdown: {},
          topProducts: [],
          topCustomers: [],
        );
      } else {
        _yearlyReport = null;
        _error = 'Format de données invalide';
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [Report] Erreur loadYearlyReport: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Charger meilleurs produits - CORRIGÉ
  Future<void> loadBestSellers({String period = 'month'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _reportService.getBestSellers(period: period);
      
      // ✅ Vérifier que la réponse est une liste
      if (response is List) {
        // ✅ Vérifier que chaque élément est un Map
        _bestSellers = response
            .where((e) => e is Map<String, dynamic>)  // Filtrer uniquement les Maps
            .map((e) => TopProduct.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        _bestSellers = [];
        _error = 'Format de données invalide pour les meilleurs produits';
      }
    } catch (e) {
      _error = e.toString();
      _bestSellers = [];
      debugPrint('❌ [Report] Erreur loadBestSellers: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Charger moins vendus - CORRIGÉ
  Future<void> loadWorstSellers({String period = 'month'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _reportService.getWorstSellers(period: period);
      
      // ✅ Vérifier que la réponse est une liste
      if (response is List) {
        // ✅ Vérifier que chaque élément est un Map
        _worstSellers = response
            .where((e) => e is Map<String, dynamic>)  // Filtrer uniquement les Maps
            .map((e) => TopProduct.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        _worstSellers = [];
        _error = 'Format de données invalide pour les moins vendus';
      }
    } catch (e) {
      _error = e.toString();
      _worstSellers = [];
      debugPrint('❌ [Report] Erreur loadWorstSellers: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger analyse des profits
  Future<void> loadProfitAnalysis({String period = 'month'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _reportService.getProfitAnalysis(period: period);
      if (response is Map<String, dynamic>) {
        _profitAnalysis = ProfitAnalysis.fromJson(response as Map<String, dynamic>);
      } else {
        _profitAnalysis = null;
        _error = 'Format de données invalide';
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [Report] Erreur loadProfitAnalysis: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Export PDF
  Future<bool> exportPDF() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _reportService.exportPDF();
      if (response is Map<String, dynamic>) {
        _exportResult = response;
      } else {
        _exportResult = {'success': true, 'message': 'PDF exporté'};
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [Report] Erreur exportPDF: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Export Excel
  Future<bool> exportExcel() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _reportService.exportExcel();
      if (response is Map<String, dynamic>) {
        _exportResult = response;
      } else {
        _exportResult = {'success': true, 'message': 'Excel exporté'};
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [Report] Erreur exportExcel: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void refreshAll() async {
    switch (_selectedPeriod) {
      case 'day':
        await loadDailyReport();
        break;
      case 'week':
        await loadWeeklyReport();
        break;
      case 'month':
        await loadMonthlyReport();
        break;
      case 'year':
        await loadYearlyReport();
        break;
    }
  }
}