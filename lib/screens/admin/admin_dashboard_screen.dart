import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final provider = context.read<AdminProvider>();
      await provider.loadDashboardStats();
      await provider.loadRecentActivities();
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final user = context.watch<AuthProvider>().user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec bienvenue
              _buildWelcomeHeader(user, isDark),
              const SizedBox(height: 16),

              // État de chargement
              if (_isLoading || provider.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Chargement du tableau de bord...'),
                      ],
                    ),
                  ),
                )
              // État d'erreur
              else if (_error != null || provider.error != null)
                _buildErrorState(provider.error ?? _error)
              // Statistiques
              else if (provider.stats != null)
                _buildStats(provider.stats!, isDark),
              
              const SizedBox(height: 16),

              // Activités récentes
              if (!_isLoading && _error == null && provider.error == null)
                _buildRecentActivities(provider, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(dynamic user, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C3AED), Color(0xFF6D28D9)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              user?.name != null && user!.name.isNotEmpty
                  ? user.name[0].toUpperCase()
                  : 'A',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bonjour ${user?.name ?? "Admin"}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Tableau de bord administrateur',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              // Naviguer vers les notifications
              Navigator.pushNamed(context, '/notifications');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              error ?? 'Une erreur est survenue',
              style: TextStyle(
                color: Colors.red.shade300,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadData,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(Map<String, dynamic> stats, bool isDark) {
    final items = [
      {
        'label': 'Utilisateurs',
        'value': stats['users'] ?? 0,
        'icon': Icons.people,
        'color': const Color(0xFF2563EB),
      },
      {
        'label': 'Catégories',
        'value': stats['categories'] ?? 0,
        'icon': Icons.category,
        'color': const Color(0xFF10B981),
      },
      {
        'label': 'Marques',
        'value': stats['brands'] ?? 0,
        'icon': Icons.branding_watermark,
        'color': const Color(0xFF8B5CF6),
      },
      {
        'label': 'Produits',
        'value': stats['products'] ?? 0,
        'icon': Icons.inventory_2,
        'color': const Color(0xFFF59E0B),
      },
      {
        'label': 'Clients',
        'value': stats['customers'] ?? 0,
        'icon': Icons.people_outline,
        'color': const Color(0xFF14B8A6),
      },
      {
        'label': 'Ventes',
        'value': stats['sales'] ?? 0,
        'icon': Icons.shopping_cart,
        'color': const Color(0xFFEF4444),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Statistiques générales',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final color = item['color'] as Color;
            
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: color.withOpacity(0.2),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      item['icon'] as IconData,
                      color: color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    (item['value'] as int).toString(),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    item['label'] as String,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentActivities(AdminProvider provider, bool isDark) {
    final activities = provider.recentActivities;
    
    if (activities.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Activités récentes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: activities.length > 5 ? 5 : activities.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final activity = activities[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: _getActivityColor(activity['type']).withOpacity(0.1),
                child: Icon(
                  _getActivityIcon(activity['type']),
                  color: _getActivityColor(activity['type']),
                  size: 20,
                ),
              ),
              title: Text(
                activity['title'] ?? 'Activité',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                activity['description'] ?? '',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              trailing: Text(
                _formatTime(activity['created_at']),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                ),
              ),
            );
          },
        ),
        if (activities.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextButton(
              onPressed: () {
                // Naviguer vers toutes les activités
                Navigator.pushNamed(context, '/activities');
              },
              child: const Text('Voir toutes les activités'),
            ),
          ),
      ],
    );
  }

  IconData _getActivityIcon(String? type) {
    switch (type) {
      case 'user':
        return Icons.person_add;
      case 'product':
        return Icons.add_shopping_cart;
      case 'sale':
        return Icons.shopping_cart;
      case 'category':
        return Icons.category;
      case 'brand':
        return Icons.branding_watermark;
      default:
        return Icons.notifications;
    }
  }

  Color _getActivityColor(String? type) {
    switch (type) {
      case 'user':
        return Colors.blue;
      case 'product':
        return Colors.orange;
      case 'sale':
        return Colors.green;
      case 'category':
        return Colors.purple;
      case 'brand':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _formatTime(dynamic dateTime) {
    if (dateTime == null) return 'Récent';
    
    try {
      final DateTime parsed;
      if (dateTime is String) {
        parsed = DateTime.parse(dateTime);
      } else if (dateTime is DateTime) {
        parsed = dateTime;
      } else {
        return 'Récent';
      }
      
      final now = DateTime.now();
      final difference = now.difference(parsed);
      
      if (difference.inDays > 0) {
        return 'Il y a ${difference.inDays}j';
      } else if (difference.inHours > 0) {
        return 'Il y a ${difference.inHours}h';
      } else if (difference.inMinutes > 0) {
        return 'Il y a ${difference.inMinutes}min';
      } else {
        return 'À l\'instant';
      }
    } catch (e) {
      return 'Récent';
    }
  }
}