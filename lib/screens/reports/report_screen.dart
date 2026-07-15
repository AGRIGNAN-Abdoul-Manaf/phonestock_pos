import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/report_provider.dart';
import '../../models/report.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'month';
  DateTime _selectedDate = DateTime.now();

  final Map<String, String> _periods = {
    'day': 'Journalier',
    'week': 'Hebdomadaire',
    'month': 'Mensuel',
    'year': 'Annuel',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadCurrentReport();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      _loadCurrentReport();
    }
  }

  Future<void> _loadCurrentReport() async {
    final provider = context.read<ReportProvider>();
    final index = _tabController.index;
    
    provider.setPeriod(['day', 'week', 'month', 'year'][index]);
    
    switch (index) {
      case 0:
        await provider.loadDailyReport();
        break;
      case 1:
        await provider.loadWeeklyReport();
        break;
      case 2:
        await provider.loadMonthlyReport();
        break;
      case 3:
        await provider.loadYearlyReport();
        break;
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      final provider = context.read<ReportProvider>();
      final index = _tabController.index;
      
      switch (index) {
        case 0:
          await provider.loadDailyReport(
            date: picked.toIso8601String().substring(0, 10)
          );
          break;
        case 1:
          await provider.loadWeeklyReport(
            startDate: picked.toIso8601String().substring(0, 10)
          );
          break;
        case 2:
          await provider.loadMonthlyReport(
            month: picked.month,
            year: picked.year
          );
          break;
        case 3:
          await provider.loadYearlyReport(year: picked.year);
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapports'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _selectDate,
            tooltip: 'Changer la date',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              setState(() => _selectedPeriod = value);
              _loadCurrentReport();
            },
            itemBuilder: (context) => _periods.entries.map((entry) {
              return PopupMenuItem<String>(
                value: entry.key,
                child: Text(entry.value),
              );
            }).toList(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Période sélectionnée
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Période: ${_periods[_selectedPeriod] ?? 'Mensuel'}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  _selectedDate.toString().substring(0, 10),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          // Tabs
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF2563EB),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFF2563EB),
            tabs: const [
              Tab(text: 'Journalier'),
              Tab(text: 'Hebdo'),
              Tab(text: 'Mensuel'),
              Tab(text: 'Annuel'),
            ],
          ),
          // Contenu
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDailyReport(provider),
                _buildWeeklyReport(provider),
                _buildMonthlyReport(provider),
                _buildYearlyReport(provider),
              ],
            ),
          ),
          // Boutons export
          _buildExportButtons(provider),
        ],
      ),
    );
  }

  Widget _buildExportButtons(ReportProvider provider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade900
            : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: provider.isLoading ? null : () async {
                final success = await provider.exportPDF();
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ PDF exporté avec succès'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
              label: const Text('PDF'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: provider.isLoading ? null : () async {
                final success = await provider.exportExcel();
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Excel exporté avec succès'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.table_chart, color: Colors.green),
              label: const Text('Excel'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyReport(ReportProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.dailyReport == null) {
      return const Center(child: Text('Aucune donnée disponible'));
    }

    final report = provider.dailyReport!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCard(
            title: 'Rapport du ${report.date}',
            totalSales: report.totalSales,
            totalRevenue: report.totalRevenue,
            averageSale: report.averageSale,
            totalTax: report.totalTax,
            totalDiscount: report.totalDiscount,
          ),
          const SizedBox(height: 16),
          if (report.topProducts.isNotEmpty)
            _buildTopProducts(report.topProducts),
          if (report.salesByHour.isNotEmpty)
            _buildSalesByHour(report.salesByHour),
        ],
      ),
    );
  }

  Widget _buildWeeklyReport(ReportProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.weeklyReport == null) {
      return const Center(child: Text('Aucune donnée disponible'));
    }

    final report = provider.weeklyReport!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCard(
            title: 'Rapport du ${report.startDate} au ${report.endDate}',
            totalSales: report.totalSales,
            totalRevenue: report.totalRevenue,
            averageSale: report.averageDaily,
            totalTax: report.totalTax,
            totalDiscount: report.totalDiscount,
          ),
          const SizedBox(height: 16),
          if (report.dailyBreakdown.isNotEmpty)
            _buildDailyBreakdown(report.dailyBreakdown),
          if (report.topProducts.isNotEmpty)
            _buildTopProducts(report.topProducts),
        ],
      ),
    );
  }

  Widget _buildMonthlyReport(ReportProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.monthlyReport == null) {
      return const Center(child: Text('Aucune donnée disponible'));
    }

    final report = provider.monthlyReport!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCard(
            title: report.month,
            totalSales: report.totalSales,
            totalRevenue: report.totalRevenue,
            averageSale: report.averageDaily,
            totalTax: report.totalTax,
            totalDiscount: report.totalDiscount,
          ),
          const SizedBox(height: 16),
          if (report.topProducts.isNotEmpty)
            _buildTopProducts(report.topProducts),
          if (report.topCustomers.isNotEmpty)
            _buildTopCustomers(report.topCustomers),
        ],
      ),
    );
  }

  Widget _buildYearlyReport(ReportProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.yearlyReport == null) {
      return const Center(child: Text('Aucune donnée disponible'));
    }

    final report = provider.yearlyReport!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCard(
            title: 'Rapport ${report.year}',
            totalSales: report.totalSales,
            totalRevenue: report.totalRevenue,
            averageSale: report.totalSales > 0 ? report.totalRevenue / report.totalSales : 0,
            totalTax: report.totalTax,
            totalDiscount: report.totalDiscount,
          ),
          const SizedBox(height: 16),
          if (report.monthlyBreakdown.isNotEmpty)
            _buildMonthlyBreakdown(report.monthlyBreakdown),
          if (report.topProducts.isNotEmpty)
            _buildTopProducts(report.topProducts),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int totalSales,
    required double totalRevenue,
    required double averageSale,
    required double totalTax,
    required double totalDiscount,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Ventes', totalSales.toString(), Icons.shopping_cart),
              _buildStatItem('CA', '${totalRevenue.toStringAsFixed(0)} CFA', Icons.money),
              _buildStatItem('Moyenne', '${averageSale.toStringAsFixed(0)} CFA', Icons.trending_up),
            ],
          ),
          const Divider(color: Colors.white24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('TVA', '${totalTax.toStringAsFixed(0)} CFA', Icons.receipt),
              _buildStatItem('Remise', '${totalDiscount.toStringAsFixed(0)} CFA', Icons.local_offer),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildTopProducts(List<TopProduct> products) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🏆 Produits les plus vendus',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...products.take(5).map((product) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${products.indexOf(product) + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    product.product,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${product.totalSold} vendus',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${product.totalRevenue.toStringAsFixed(0)} CFA',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTopCustomers(List<TopCustomer> customers) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '👤 Meilleurs clients',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...customers.take(5).map((customer) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    customer.customer,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${customer.totalPurchases} achats',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${customer.totalSpent.toStringAsFixed(0)} CFA',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSalesByHour(Map<String, SalesByHour> salesByHour) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📊 Ventes par heure',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...salesByHour.entries.map((entry) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Text(
                    '${entry.key}h',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: entry.value.revenue / 10000,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${entry.value.revenue.toStringAsFixed(0)} CFA',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildDailyBreakdown(Map<String, DailyBreakdown> breakdown) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📅 Répartition journalière',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...breakdown.entries.map((entry) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 100,
                  child: Text(
                    entry.key,
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: entry.value.revenue / 10000,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${entry.value.revenue.toStringAsFixed(0)} CFA',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildMonthlyBreakdown(Map<String, MonthlyBreakdown> breakdown) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📅 Répartition mensuelle',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...breakdown.entries.map((entry) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Text(
                    entry.key,
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: entry.value.revenue / 100000,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${entry.value.revenue.toStringAsFixed(0)} CFA',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}