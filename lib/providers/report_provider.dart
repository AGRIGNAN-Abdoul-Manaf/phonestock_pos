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
      _dailyReport = await _reportService.getDailyReport(date: date);
    } catch (e) {
      _error = e.toString();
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
      _weeklyReport = await _reportService.getWeeklyReport(startDate: startDate);
    } catch (e) {
      _error = e.toString();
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
      _monthlyReport = await _reportService.getMonthlyReport(month: month, year: year);
    } catch (e) {
      _error = e.toString();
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
      _yearlyReport = await _reportService.getYearlyReport(year: year);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger meilleurs produits
  Future<void> loadBestSellers({String period = 'month'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bestSellers = await _reportService.getBestSellers(period: period);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger moins vendus
  Future<void> loadWorstSellers({String period = 'month'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _worstSellers = await _reportService.getWorstSellers(period: period);
    } catch (e) {
      _error = e.toString();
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
      _profitAnalysis = await _reportService.getProfitAnalysis(period: period);
    } catch (e) {
      _error = e.toString();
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
      _exportResult = await _reportService.exportPDF();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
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
      _exportResult = await _reportService.exportExcel();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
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
}