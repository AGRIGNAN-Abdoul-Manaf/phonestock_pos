import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../models/product.dart';

class ProductHistoryTab extends StatefulWidget {
  final int productId;
  const ProductHistoryTab({super.key, required this.productId});

  @override
  State<ProductHistoryTab> createState() => _ProductHistoryTabState();
}

class _ProductHistoryTabState extends State<ProductHistoryTab> {
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      // Simuler des données d'historique
      await Future.delayed(const Duration(seconds: 1));
      _history = [
        {
          'type': 'stock',
          'action': 'Ajustement stock',
          'details': 'Quantité: +5 unités',
          'user': 'Admin',
          'date': DateTime.now().subtract(const Duration(days: 1)),
          'amount': null,
        },
        {
          'type': 'sale',
          'action': 'Vente',
          'details': '2 unités vendues',
          'user': 'Caissier',
          'date': DateTime.now().subtract(const Duration(days: 2)),
          'amount': '2 500 CFA',
        },
        {
          'type': 'stock',
          'action': 'Réapprovisionnement',
          'details': 'Quantité: +10 unités',
          'user': 'Admin',
          'date': DateTime.now().subtract(const Duration(days: 5)),
          'amount': null,
        },
        {
          'type': 'sale',
          'action': 'Vente',
          'details': '1 unité vendue',
          'user': 'Caissier',
          'date': DateTime.now().subtract(const Duration(days: 7)),
          'amount': '1 250 CFA',
        },
        {
          'type': 'edit',
          'action': 'Modification prix',
          'details': 'Prix: 1 200 → 1 500 CFA',
          'user': 'Admin',
          'date': DateTime.now().subtract(const Duration(days: 10)),
          'amount': null,
        },
      ];
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_history.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Aucun historique',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Aucune activité enregistrée pour ce produit',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _history.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final item = _history[index];
        return _buildHistoryItem(item);
      },
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    IconData icon;
    Color color;
    
    switch (item['type']) {
      case 'sale':
        icon = Icons.shopping_cart;
        color = Colors.green;
        break;
      case 'stock':
        icon = Icons.inventory;
        color = Colors.blue;
        break;
      case 'edit':
        icon = Icons.edit;
        color = Colors.orange;
        break;
      default:
        icon = Icons.history;
        color = Colors.grey;
    }

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['action'],
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                item['details'],
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              Row(
                children: [
                  Text(
                    'Par: ${item['user']}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '•',
                    style: TextStyle(
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(item['date']),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (item['amount'] != null)
          Text(
            item['amount'],
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF2563EB),
              fontSize: 14,
            ),
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Aujourd\'hui';
    } else if (difference.inDays == 1) {
      return 'Hier';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} jours';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}