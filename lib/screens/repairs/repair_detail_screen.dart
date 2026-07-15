import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/repair_provider.dart';
import '../../models/repair.dart';
import 'repair_form_screen.dart';

class RepairDetailScreen extends StatefulWidget {
  final int repairId;
  const RepairDetailScreen({super.key, required this.repairId});

  @override
  State<RepairDetailScreen> createState() => _RepairDetailScreenState();
}

class _RepairDetailScreenState extends State<RepairDetailScreen> {
  Repair? _repair;
  bool _isLoading = true;

  final Map<String, String> _statuses = {
    'received': 'Reçu',
    'diagnostic': 'Diagnostic',
    'in_progress': 'En réparation',
    'completed': 'Terminé',
    'delivered': 'Livré',
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final provider = context.read<RepairProvider>();
      final repair = provider.repairs.firstWhere(
        (r) => r.id == widget.repairId,
        orElse: () => throw Exception('Réparation non trouvée'),
      );
      
      setState(() {
        _repair = repair;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    final success = await context.read<RepairProvider>().updateStatus(
      widget.repairId,
      newStatus,
    );
    
    if (success && mounted) {
      await _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Statut mis à jour : ${_statuses[newStatus] ?? newStatus}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Détails de la réparation'),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_repair == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Détails de la réparation'),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text('Réparation non trouvée')),
      );
    }

    final repair = _repair!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la réparation'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RepairFormScreen(repairId: repair.id),
                ),
              ).then((_) => _loadData());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            _buildHeader(repair),
            const SizedBox(height: 16),

            // Informations
            _buildInfo(repair, isDark),
            const SizedBox(height: 16),

            // Actions
            _buildActions(repair),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Repair repair) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  repair.repairNumber,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: repair.statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: repair.statusColor.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      repair.statusIcon,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      repair.statusLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.person, size: 16, color: Colors.white70),
              const SizedBox(width: 8),
              Text(
                repair.customerName ?? 'Client inconnu',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.devices, size: 16, color: Colors.white70),
              const SizedBox(width: 8),
              Text(
                '${repair.deviceType} - ${repair.deviceModel}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          if (repair.imei != null)
            Row(
              children: [
                const Icon(Icons.qr_code, size: 16, color: Colors.white70),
                const SizedBox(width: 8),
                Text(
                  'IMEI: ${repair.imei}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Colors.white70),
              const SizedBox(width: 8),
              Text(
                'Reçu le ${repair.receivedDate.toString().substring(0, 10)}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfo(Repair repair, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informations de la réparation',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Problème', repair.issueDescription),
          if (repair.diagnostic != null)
            _buildInfoRow('Diagnostic', repair.diagnostic!),
          if (repair.estimatedCost != null)
            _buildInfoRow('Coût estimé', '${repair.estimatedCost!.toStringAsFixed(0)} CFA'),
          if (repair.finalCost != null)
            _buildInfoRow('Coût final', '${repair.finalCost!.toStringAsFixed(0)} CFA'),
          if (repair.technicianName != null)
            _buildInfoRow('Technicien', repair.technicianName!),
          if (repair.completedDate != null)
            _buildInfoRow('Terminé le', repair.completedDate!.toString().substring(0, 10)),
          if (repair.deliveredDate != null)
            _buildInfoRow('Livré le', repair.deliveredDate!.toString().substring(0, 10)),
          if (repair.notes != null)
            _buildInfoRow('Notes', repair.notes!),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(Repair repair) {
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
            'Changer le statut',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _statuses.entries.map((entry) {
              final isActive = repair.status == entry.key;
              return FilterChip(
                label: Text(entry.value),
                selected: isActive,
                onSelected: (selected) {
                  if (selected && repair.status != entry.key) {
                    _updateStatus(entry.key);
                  }
                },
                selectedColor: repair.statusColor,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: isActive ? Colors.white : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}