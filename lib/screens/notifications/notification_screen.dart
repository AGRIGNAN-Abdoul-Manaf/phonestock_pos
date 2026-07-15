import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notification_provider.dart';
import '../../models/notification.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isSelectionMode = false;
  List<int> _selectedIds = [];

  final Map<String, String> _typeFilters = {
    '': 'Tous',
    'sale': 'Ventes',
    'stock_low': 'Stock faible',
    'stock_out': 'Rupture',
    'repair_completed': 'Réparations',
    'warranty_expired': 'Garanties',
    'system': 'Système',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final provider = context.read<NotificationProvider>();
    await provider.loadNotifications(refresh: true);
    await provider.loadStats();
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
      _isSelectionMode = _selectedIds.isNotEmpty;
    });
  }

  Future<void> _confirmBulkDelete() async {
    if (_selectedIds.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer les notifications'),
        content: Text(
          'Voulez-vous vraiment supprimer ${_selectedIds.length} notification(s) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await context.read<NotificationProvider>().bulkDelete(_selectedIds);
      if (result['success'] == true && context.mounted) {
        setState(() {
          _selectedIds.clear();
          _isSelectionMode = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Notifications supprimées'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode
            ? Text('${_selectedIds.length} sélectionné(s)')
            : const Text('Notifications'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isSelectionMode) ...[
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _confirmBulkDelete,
              tooltip: 'Supprimer sélection',
            ),
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                setState(() {
                  _selectedIds.clear();
                  _isSelectionMode = false;
                });
              },
              tooltip: 'Désélectionner',
            ),
          ] else ...[
            // Compteur non lues
            if (provider.unreadCount > 0)
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_active),
                    onPressed: () => provider.toggleUnreadOnly(),
                    tooltip: 'Filtrer non lues',
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${provider.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            IconButton(
              icon: const Icon(Icons.done_all),
              onPressed: provider.unreadCount > 0
                  ? () async {
                      final success = await provider.markAllAsRead();
                      if (success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✅ Toutes les notifications sont lues'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    }
                  : null,
              tooltip: 'Tout marquer comme lu',
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // Statistiques
          if (provider.stats != null)
            _buildStats(provider.stats!),
          // Filtres
          _buildFilters(provider, isDark),
          // Contenu
          Expanded(
            child: _buildContent(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(NotificationStats stats) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', stats.total.toString(), Colors.blue),
          _buildStatItem('Non lues', stats.unread.toString(), Colors.red),
          _buildStatItem('Lues', stats.read.toString(), Colors.green),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildFilters(NotificationProvider provider, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ..._typeFilters.entries.map((entry) {
              final isActive = provider.typeFilter == entry.key;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Text(entry.value),
                  selected: isActive,
                  onSelected: (selected) {
                    if (selected) {
                      provider.setTypeFilter(entry.key);
                    } else {
                      provider.setTypeFilter('');
                    }
                  },
                  selectedColor: const Color(0xFF2563EB),
                  labelStyle: TextStyle(
                    color: isActive ? Colors.white : null,
                  ),
                ),
              );
            }),
            if (provider.showUnreadOnly)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Chip(
                  label: const Text('Non lues'),
                  backgroundColor: Colors.red.shade100,
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => provider.toggleUnreadOnly(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(NotificationProvider provider) {
    if (provider.isLoading && provider.notifications.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Chargement des notifications...'),
          ],
        ),
      );
    }

    if (provider.error != null && provider.notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              provider.error!,
              style: TextStyle(color: Colors.red.shade300),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (provider.notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              'Aucune notification',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Les notifications apparaîtront ici',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (!provider.isLoadingMore &&
              provider.hasMore &&
              scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent * 0.8) {
            provider.loadMore();
          }
          return false;
        },
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: provider.notifications.length + (provider.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == provider.notifications.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _buildNotificationCard(
              provider.notifications[index],
              provider,
            );
          },
        ),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem notification, NotificationProvider provider) {
    final isSelected = _selectedIds.contains(notification.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: Key(notification.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        provider.deleteNotification(notification.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification supprimée'),
            duration: Duration(seconds: 1),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        color: notification.isRead
            ? null
            : (isDark ? Colors.grey.shade800 : Colors.blue.shade50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isSelected
              ? BorderSide(color: const Color(0xFF2563EB), width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: () {
            if (_isSelectionMode) {
              _toggleSelection(notification.id);
            } else if (!notification.isRead) {
              provider.markAsRead(notification.id);
            }
          },
          onLongPress: () {
            if (!_isSelectionMode) {
              _toggleSelection(notification.id);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Sélection
                if (_isSelectionMode)
                  Checkbox(
                    value: isSelected,
                    onChanged: (_) => _toggleSelection(notification.id),
                    activeColor: const Color(0xFF2563EB),
                  ),
                // Icône
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: notification.typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getIconData(notification.typeIcon),
                    color: notification.typeColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                // Contenu
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: TextStyle(
                          fontWeight: notification.isRead
                              ? FontWeight.normal
                              : FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            notification.typeLabelText,
                            style: TextStyle(
                              fontSize: 10,
                              color: notification.typeColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '•',
                            style: TextStyle(
                              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            notification.timeAgo ?? 'Récent',
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Non lu indicator
                if (!notification.isRead)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Méthode helper pour convertir le nom de l'icône en IconData
  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'inventory_2':
        return Icons.inventory_2;
      case 'warning':
        return Icons.warning;
      case 'warning_amber':
        return Icons.warning_amber;
      case 'build':
        return Icons.build;
      case 'shield_off':
        return Icons.shield; // ✅ Remplacement de shield_off par shield
      case 'notifications':
        return Icons.notifications;
      default:
        return Icons.notifications;
    }
  }
}