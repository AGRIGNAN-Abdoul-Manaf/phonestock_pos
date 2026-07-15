import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/customer_provider.dart';
import '../../models/customer.dart';
import 'customer_form_screen.dart';
import 'customer_detail_screen.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final provider = context.read<CustomerProvider>();
    await provider.loadCustomers(refresh: true);
    await provider.loadStats();
  }

  void _searchCustomers(String query) {
    context.read<CustomerProvider>().setSearchQuery(query);
  }

  Future<void> _confirmBulkDelete() async {
    final provider = context.read<CustomerProvider>();
    if (provider.selectedCustomers.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer les clients'),
        content: Text(
          'Voulez-vous vraiment supprimer ${provider.selectedCustomers.length} client(s) ?',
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
      final ids = provider.selectedCustomers.map((c) => c.id).toList();
      final result = await provider.bulkDelete(ids);
      
      if (result['success'] == true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Clients supprimés'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Erreur lors de la suppression'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: provider.isSelectionMode
            ? Text('${provider.selectedCount} sélectionné(s)')
            : const Text('Clients'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (provider.isSelectionMode) ...[
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _confirmBulkDelete,
              tooltip: 'Supprimer sélection',
            ),
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                provider.clearSelection();
              },
              tooltip: 'Désélectionner',
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CustomerFormScreen(),
                  ),
                ).then((_) => _loadData());
              },
              tooltip: 'Ajouter un client',
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // Statistiques
          if (provider.stats != null)
            _buildStats(provider.stats!),
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher un client...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _searchCustomers('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                    ),
                    onChanged: _searchCustomers,
                  ),
                ),
                if (!provider.isSelectionMode) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.select_all),
                    onPressed: provider.customers.isNotEmpty
                        ? () => provider.selectAll()
                        : null,
                    color: const Color(0xFF2563EB),
                    tooltip: 'Sélectionner tout',
                  ),
                ],
              ],
            ),
          ),
          // Liste
          Expanded(
            child: _buildContent(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(CustomerStats stats) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', stats.total.toString(), Colors.blue),
          _buildStatItem('Actifs', stats.active.toString(), Colors.green),
          _buildStatItem('Nouveaux', stats.newThisMonth.toString(), Colors.orange),
          _buildStatItem('Dépenses', '${stats.totalSpent.toStringAsFixed(0)} CFA', Colors.purple),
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

  Widget _buildContent(CustomerProvider provider) {
    if (provider.isLoading && provider.customers.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Chargement des clients...'),
          ],
        ),
      );
    }

    if (provider.error != null && provider.customers.isEmpty) {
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

    if (provider.customers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              'Aucun client',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Ajoutez votre premier client',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CustomerFormScreen(),
                  ),
                ).then((_) => _loadData());
              },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un client'),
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
          itemCount: provider.customers.length + (provider.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == provider.customers.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _buildCustomerCard(provider.customers[index], provider);
          },
        ),
      ),
    );
  }

  Widget _buildCustomerCard(Customer customer, CustomerProvider provider) {
    final isSelected = provider.selectedCustomers.contains(customer);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(color: const Color(0xFF2563EB), width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: provider.isSelectionMode
            ? () => provider.toggleSelection(customer)
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CustomerDetailScreen(customerId: customer.id),
                  ),
                ).then((_) => _loadData());
              },
        onLongPress: () {
          if (!provider.isSelectionMode) {
            provider.toggleSelection(customer);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Checkbox en mode sélection
              if (provider.isSelectionMode)
                Checkbox(
                  value: isSelected,
                  onChanged: (_) => provider.toggleSelection(customer),
                  activeColor: const Color(0xFF2563EB),
                ),
              // Avatar
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.blue.shade100,
                child: Text(
                  customer.initials,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Infos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.phone, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          customer.phone,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (customer.email != null) ...[
                          const Icon(Icons.email, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            customer.email!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                    if (customer.purchaseCount > 0)
                      Text(
                        '${customer.purchaseCount} achat(s) - ${customer.totalPurchases.toStringAsFixed(0)} CFA',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
              // Statut
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: customer.isActive
                      ? Colors.green.shade100
                      : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  customer.isActive ? 'Actif' : 'Inactif',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: customer.isActive ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}