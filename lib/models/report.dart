// lib/models/report.dart

class DailyReport {
  final String date;
  final int totalSales;
  final double totalRevenue;
  final double totalTax;
  final double totalDiscount;
  final double averageSale;
  final Map<String, PaymentMethodReport> paymentMethods;
  final List<TopProduct> topProducts;
  final Map<String, SalesByHour> salesByHour;

  DailyReport({
    required this.date,
    required this.totalSales,
    required this.totalRevenue,
    required this.totalTax,
    required this.totalDiscount,
    required this.averageSale,
    required this.paymentMethods,
    required this.topProducts,
    required this.salesByHour,
  });

  factory DailyReport.fromJson(Map<String, dynamic> json) {
    return DailyReport(
      date: json['date'] ?? '',
      totalSales: json['total_sales'] ?? 0,
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalTax: (json['total_tax'] ?? 0).toDouble(),
      totalDiscount: (json['total_discount'] ?? 0).toDouble(),
      averageSale: (json['average_sale'] ?? 0).toDouble(),
      paymentMethods: (json['payment_methods'] as Map? ?? {}).map(
        (key, value) => MapEntry(
          key, 
          value is Map<String, dynamic> 
              ? PaymentMethodReport.fromJson(value) 
              : PaymentMethodReport(count: 0, amount: 0)
        ),
      ),
      topProducts: (json['top_products'] as List? ?? [])
          .map((e) => e is Map<String, dynamic> ? TopProduct.fromJson(e) : TopProduct(product: '', totalSold: 0, totalRevenue: 0, price: 0))
          .toList(),
      salesByHour: (json['sales_by_hour'] as Map? ?? {}).map(
        (key, value) => MapEntry(
          key, 
          value is Map<String, dynamic> 
              ? SalesByHour.fromJson(value) 
              : SalesByHour(count: 0, revenue: 0)
        ),
      ),
    );
  }
}

class WeeklyReport {
  final String startDate;
  final String endDate;
  final int totalSales;
  final double totalRevenue;
  final double totalTax;
  final double totalDiscount;
  final double averageDaily;
  final Map<String, DailyBreakdown> dailyBreakdown;
  final List<TopProduct> topProducts;
  final Map<String, PaymentMethodReport> paymentMethods;

  WeeklyReport({
    required this.startDate,
    required this.endDate,
    required this.totalSales,
    required this.totalRevenue,
    required this.totalTax,
    required this.totalDiscount,
    required this.averageDaily,
    required this.dailyBreakdown,
    required this.topProducts,
    required this.paymentMethods,
  });

  factory WeeklyReport.fromJson(Map<String, dynamic> json) {
    return WeeklyReport(
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      totalSales: json['total_sales'] ?? 0,
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalTax: (json['total_tax'] ?? 0).toDouble(),
      totalDiscount: (json['total_discount'] ?? 0).toDouble(),
      averageDaily: (json['average_daily'] ?? 0).toDouble(),
      dailyBreakdown: (json['daily_breakdown'] as Map? ?? {}).map(
        (key, value) => MapEntry(
          key, 
          value is Map<String, dynamic> 
              ? DailyBreakdown.fromJson(value) 
              : DailyBreakdown(count: 0, revenue: 0)
        ),
      ),
      topProducts: (json['top_products'] as List? ?? [])
          .map((e) => e is Map<String, dynamic> ? TopProduct.fromJson(e) : TopProduct(product: '', totalSold: 0, totalRevenue: 0, price: 0))
          .toList(),
      paymentMethods: (json['payment_methods'] as Map? ?? {}).map(
        (key, value) => MapEntry(
          key, 
          value is Map<String, dynamic> 
              ? PaymentMethodReport.fromJson(value) 
              : PaymentMethodReport(count: 0, amount: 0)
        ),
      ),
    );
  }
}

class MonthlyReport {
  final String month;
  final String startDate;
  final String endDate;
  final int totalSales;
  final double totalRevenue;
  final double totalTax;
  final double totalDiscount;
  final double averageDaily;
  final Map<String, DailyBreakdown> dailyBreakdown;
  final List<TopProduct> topProducts;
  final List<TopCustomer> topCustomers;
  final Map<String, PaymentMethodReport> paymentMethods;

  MonthlyReport({
    required this.month,
    required this.startDate,
    required this.endDate,
    required this.totalSales,
    required this.totalRevenue,
    required this.totalTax,
    required this.totalDiscount,
    required this.averageDaily,
    required this.dailyBreakdown,
    required this.topProducts,
    required this.topCustomers,
    required this.paymentMethods,
  });

  factory MonthlyReport.fromJson(Map<String, dynamic> json) {
    return MonthlyReport(
      month: json['month'] ?? '',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      totalSales: json['total_sales'] ?? 0,
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalTax: (json['total_tax'] ?? 0).toDouble(),
      totalDiscount: (json['total_discount'] ?? 0).toDouble(),
      averageDaily: (json['average_daily'] ?? 0).toDouble(),
      dailyBreakdown: (json['daily_breakdown'] as Map? ?? {}).map(
        (key, value) => MapEntry(
          key, 
          value is Map<String, dynamic> 
              ? DailyBreakdown.fromJson(value) 
              : DailyBreakdown(count: 0, revenue: 0)
        ),
      ),
      topProducts: (json['top_products'] as List? ?? [])
          .map((e) => e is Map<String, dynamic> ? TopProduct.fromJson(e) : TopProduct(product: '', totalSold: 0, totalRevenue: 0, price: 0))
          .toList(),
      topCustomers: (json['top_customers'] as List? ?? [])
          .map((e) => e is Map<String, dynamic> ? TopCustomer.fromJson(e) : TopCustomer(customer: '', totalPurchases: 0, totalSpent: 0))
          .toList(),
      paymentMethods: (json['payment_methods'] as Map? ?? {}).map(
        (key, value) => MapEntry(
          key, 
          value is Map<String, dynamic> 
              ? PaymentMethodReport.fromJson(value) 
              : PaymentMethodReport(count: 0, amount: 0)
        ),
      ),
    );
  }
}

class YearlyReport {
  final int year;
  final int totalSales;
  final double totalRevenue;
  final double totalTax;
  final double totalDiscount;
  final Map<String, MonthlyBreakdown> monthlyBreakdown;
  final Map<String, QuarterlyBreakdown> quarterlyBreakdown;
  final List<TopProduct> topProducts;
  final List<TopCustomer> topCustomers;

  YearlyReport({
    required this.year,
    required this.totalSales,
    required this.totalRevenue,
    required this.totalTax,
    required this.totalDiscount,
    required this.monthlyBreakdown,
    required this.quarterlyBreakdown,
    required this.topProducts,
    required this.topCustomers,
  });

  factory YearlyReport.fromJson(Map<String, dynamic> json) {
    return YearlyReport(
      year: json['year'] ?? 0,
      totalSales: json['total_sales'] ?? 0,
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalTax: (json['total_tax'] ?? 0).toDouble(),
      totalDiscount: (json['total_discount'] ?? 0).toDouble(),
      monthlyBreakdown: (json['monthly_breakdown'] as Map? ?? {}).map(
        (key, value) => MapEntry(
          key, 
          value is Map<String, dynamic> 
              ? MonthlyBreakdown.fromJson(value) 
              : MonthlyBreakdown(count: 0, revenue: 0)
        ),
      ),
      quarterlyBreakdown: (json['quarterly_breakdown'] as Map? ?? {}).map(
        (key, value) => MapEntry(
          key, 
          value is Map<String, dynamic> 
              ? QuarterlyBreakdown.fromJson(value) 
              : QuarterlyBreakdown(count: 0, revenue: 0)
        ),
      ),
      topProducts: (json['top_products'] as List? ?? [])
          .map((e) => e is Map<String, dynamic> ? TopProduct.fromJson(e) : TopProduct(product: '', totalSold: 0, totalRevenue: 0, price: 0))
          .toList(),
      topCustomers: (json['top_customers'] as List? ?? [])
          .map((e) => e is Map<String, dynamic> ? TopCustomer.fromJson(e) : TopCustomer(customer: '', totalPurchases: 0, totalSpent: 0))
          .toList(),
    );
  }
}

// ✅ TOP PRODUCT - CORRIGÉ
class TopProduct {
  final String product;
  final String? sku;
  final int totalSold;
  final double totalRevenue;
  final double price;

  TopProduct({
    required this.product,
    this.sku,
    required this.totalSold,
    required this.totalRevenue,
    required this.price,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    return TopProduct(
      product: json['product'] ?? json['name'] ?? '',
      sku: json['sku'],
      totalSold: json['total_sold'] ?? json['quantity'] ?? 0,
      totalRevenue: (json['total_revenue'] ?? json['revenue'] ?? 0).toDouble(),
      price: (json['price'] ?? 0).toDouble(),
    );
  }
}

class TopCustomer {
  final String customer;
  final String? phone;
  final int totalPurchases;
  final double totalSpent;

  TopCustomer({
    required this.customer,
    this.phone,
    required this.totalPurchases,
    required this.totalSpent,
  });

  factory TopCustomer.fromJson(Map<String, dynamic> json) {
    return TopCustomer(
      customer: json['customer'] ?? json['name'] ?? '',
      phone: json['phone'],
      totalPurchases: json['total_purchases'] ?? json['count'] ?? 0,
      totalSpent: (json['total_spent'] ?? json['amount'] ?? 0).toDouble(),
    );
  }
}

class PaymentMethodReport {
  final int count;
  final double amount;

  PaymentMethodReport({
    required this.count,
    required this.amount,
  });

  factory PaymentMethodReport.fromJson(Map<String, dynamic> json) {
    return PaymentMethodReport(
      count: json['count'] ?? 0,
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}

class SalesByHour {
  final int count;
  final double revenue;

  SalesByHour({
    required this.count,
    required this.revenue,
  });

  factory SalesByHour.fromJson(Map<String, dynamic> json) {
    return SalesByHour(
      count: json['count'] ?? 0,
      revenue: (json['revenue'] ?? 0).toDouble(),
    );
  }
}

class DailyBreakdown {
  final int count;
  final double revenue;

  DailyBreakdown({
    required this.count,
    required this.revenue,
  });

  factory DailyBreakdown.fromJson(Map<String, dynamic> json) {
    return DailyBreakdown(
      count: json['count'] ?? 0,
      revenue: (json['revenue'] ?? 0).toDouble(),
    );
  }
}

class MonthlyBreakdown {
  final int count;
  final double revenue;

  MonthlyBreakdown({
    required this.count,
    required this.revenue,
  });

  factory MonthlyBreakdown.fromJson(Map<String, dynamic> json) {
    return MonthlyBreakdown(
      count: json['count'] ?? 0,
      revenue: (json['revenue'] ?? 0).toDouble(),
    );
  }
}

class QuarterlyBreakdown {
  final int count;
  final double revenue;

  QuarterlyBreakdown({
    required this.count,
    required this.revenue,
  });

  factory QuarterlyBreakdown.fromJson(Map<String, dynamic> json) {
    return QuarterlyBreakdown(
      count: json['count'] ?? 0,
      revenue: (json['revenue'] ?? 0).toDouble(),
    );
  }
}

class ProfitAnalysis {
  final String startDate;
  final String endDate;
  final String period;
  final double totalRevenue;
  final double costOfGoods;
  final double profit;
  final double profitMargin;
  final int salesCount;
  final double averageProfit;

  ProfitAnalysis({
    required this.startDate,
    required this.endDate,
    required this.period,
    required this.totalRevenue,
    required this.costOfGoods,
    required this.profit,
    required this.profitMargin,
    required this.salesCount,
    required this.averageProfit,
  });

  factory ProfitAnalysis.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    final period = data['period'] ?? {};
    return ProfitAnalysis(
      startDate: period['start_date'] ?? '',
      endDate: period['end_date'] ?? '',
      period: period['period'] ?? '',
      totalRevenue: (data['total_revenue'] ?? 0).toDouble(),
      costOfGoods: (data['cost_of_goods'] ?? 0).toDouble(),
      profit: (data['profit'] ?? 0).toDouble(),
      profitMargin: (data['profit_margin'] ?? 0).toDouble(),
      salesCount: data['sales_count'] ?? 0,
      averageProfit: (data['average_profit'] ?? 0).toDouble(),
    );
  }
}