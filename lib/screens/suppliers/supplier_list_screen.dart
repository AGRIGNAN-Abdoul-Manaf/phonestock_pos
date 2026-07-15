import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/supplier_provider.dart';
import '../../models/supplier.dart';
import 'supplier_form_screen.dart';
import 'supplier_detail_screen.dart';

class SupplierListScreen extends StatefulWidget {
  const SupplierListScreen({super.key});

  @override
  State<SupplierListScreen> createState() => _SupplierListScreenState();
}

class _SupplierListScreenState extends State<SupplierListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final provider = context.read<SupplierProvider>();
    await provider.loadSuppliers(refresh: true);
    await provider.loadStats();
  }

  void _searchSuppliers(String query) {
    context.read<SupplierProvider>().setSearchQuery(query);
  }

  Future<void> _confirmBulkDelete() async {
    final provider = context.read<SupplierProvider>();
    if (provider.selectedSuppliers.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer les fournisseurs'),
        content: Text(
          'Voulez-vous vraiment supprimer ${provider.selectedSuppliers.length} fournisseur(s) ?',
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
      final ids = provider.selectedSuppliers.map((s) => s.id).toList();
      final result = await provider.bulkDelete(ids);
      
      if (result['success'] == true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Fournisseurs supprimés'),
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
    final provider = context.watch<SupplierProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: provider.isSelectionMode
            ? Text('${provider.selectedCount} sélectionné(s)')
            : const Text('Fournisseurs'),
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
              onPressed: () => provider.clearSelection(),
              tooltip: 'Désélectionner',
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SupplierFormScreen(),
                  ),
                ).then((_) => _loadData());
              },
              tooltip: 'Ajouter un fournisseur',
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
                      hintText: 'Rechercher un fournisseur...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _searchSuppliers('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                    ),
                    onChanged: _searchSuppliers,
                  ),
                ),
                if (!provider.isSelectionMode) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.select_all),
                    onPressed: provider.suppliers.isNotEmpty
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

  Widget _buildStats(SupplierStats stats) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', stats.total.toString(), Colors.blue),
          _buildStatItem('Actifs', stats.active.toString(), Colors.green),
          _buildStatItem('Livraisons', stats.totalDeliveries.toString(), Colors.orange),
          _buildStatItem('Valeur', '${stats.totalValue.toStringAsFixed(0)} CFA', Colors.purple),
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

  Widget _buildContent(SupplierProvider provider) {
    if (provider.isLoading && provider.suppliers.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Chargement des fournisseurs...'),
          ],
        ),
      );
    }

    if (provider.error != null && provider.suppliers.isEmpty) {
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

    if (provider.suppliers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.business_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              'Aucun fournisseur',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Ajoutez votre premier fournisseur',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SupplierFormScreen(),
                  ),
                ).then((_) => _loadData());
              },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un fournisseur'),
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
          itemCount: provider.suppliers.length + (provider.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == provider.suppliers.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _buildSupplierCard(provider.suppliers[index], provider);
          },
        ),
      ),
    );
  }

  Widget _buildSupplierCard(Supplier supplier, SupplierProvider provider) {
    final isSelected = provider.selectedSuppliers.contains(supplier);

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
            ? () => provider.toggleSelection(supplier)
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SupplierDetailScreen(supplierId: supplier.id),
                  ),
                ).then((_) => _loadData());
              },
        onLongPress: () {
          if (!provider.isSelectionMode) {
            provider.toggleSelection(supplier);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (provider.isSelectionMode)
                Checkbox(
                  value: isSelected,
                  onChanged: (_) => provider.toggleSelection(supplier),
                  activeColor: const Color(0xFF2563EB),
                ),
              // Avatar
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.purple.shade100,
                child: Text(
                  supplier.name.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                    fontSize: 18,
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
                      supplier.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.person, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          supplier.contactPerson ?? 'Sans contact',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.phone, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          supplier.phone,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    if (supplier.totalDeliveries != null && supplier.totalDeliveries! > 0)
                      Text(
                        '${supplier.totalDeliveries} livraison(s)',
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
                  color: supplier.isActive
                      ? Colors.green.shade100
                      : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  supplier.isActive ? 'Actif' : 'Inactif',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: supplier.isActive ? Colors.green : Colors.red,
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