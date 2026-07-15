import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/repair_provider.dart';
import '../../providers/customer_provider.dart';
import '../../models/repair.dart';

class RepairFormScreen extends StatefulWidget {
  final int? repairId;
  const RepairFormScreen({super.key, this.repairId});

  @override
  State<RepairFormScreen> createState() => _RepairFormScreenState();
}

class _RepairFormScreenState extends State<RepairFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _deviceTypeController = TextEditingController();
  final _deviceModelController = TextEditingController();
  final _imeiController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _issueDescriptionController = TextEditingController();
  final _diagnosticController = TextEditingController();
  final _estimatedCostController = TextEditingController();
  final _notesController = TextEditingController();
  
  int? _customerId;
  String _status = 'received';
  int? _technicianId;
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
    if (widget.repairId != null) {
      _loadRepair();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadRepair() async {
    try {
      final provider = context.read<RepairProvider>();
      final repair = provider.repairs.firstWhere(
        (r) => r.id == widget.repairId,
        orElse: () => throw Exception('Réparation non trouvée'),
      );
      
      _deviceTypeController.text = repair.deviceType;
      _deviceModelController.text = repair.deviceModel;
      _imeiController.text = repair.imei ?? '';
      _serialNumberController.text = repair.serialNumber ?? '';
      _issueDescriptionController.text = repair.issueDescription;
      _diagnosticController.text = repair.diagnostic ?? '';
      _estimatedCostController.text = repair.estimatedCost?.toString() ?? '';
      _notesController.text = repair.notes ?? '';
      _customerId = repair.customerId;
      _status = repair.status;
      _technicianId = repair.technicianId;
      _isLoading = false;
      setState(() {});
    } catch (e) {
      _isLoading = false;
      setState(() {});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _saveRepair() async {
    if (!_formKey.currentState!.validate()) return;

    if (_customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un client'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final data = {
      'customer_id': _customerId,
      'device_type': _deviceTypeController.text.trim(),
      'device_model': _deviceModelController.text.trim(),
      'imei': _imeiController.text.trim().isEmpty ? null : _imeiController.text.trim(),
      'serial_number': _serialNumberController.text.trim().isEmpty 
          ? null 
          : _serialNumberController.text.trim(),
      'issue_description': _issueDescriptionController.text.trim(),
      'diagnostic': _diagnosticController.text.trim().isEmpty 
          ? null 
          : _diagnosticController.text.trim(),
      'estimated_cost': _estimatedCostController.text.trim().isEmpty 
          ? null 
          : double.tryParse(_estimatedCostController.text.trim()),
      'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      'status': _status,
      'technician_id': _technicianId,
    };

    final provider = context.read<RepairProvider>();
    bool success;

    if (widget.repairId != null) {
      success = await provider.updateRepair(widget.repairId!, data);
    } else {
      success = await provider.createRepair(data);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.repairId != null
              ? '✅ Réparation mise à jour avec succès'
              : '✅ Réparation créée avec succès'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? '❌ Erreur lors de la sauvegarde'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final customerProvider = context.watch<CustomerProvider>();

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.repairId != null ? 'Modifier réparation' : 'Nouvelle réparation'),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.repairId != null ? 'Modifier réparation' : 'Nouvelle réparation'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (widget.repairId != null)
            TextButton(
              onPressed: () => _confirmDelete(context),
              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Client
              _buildCustomerDropdown(customerProvider),
              const SizedBox(height: 16),

              // Type d'appareil
              _buildTextField(
                label: 'Type d\'appareil *',
                controller: _deviceTypeController,
                icon: Icons.devices,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le type est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Modèle
              _buildTextField(
                label: 'Modèle *',
                controller: _deviceModelController,
                icon: Icons.phone_android,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le modèle est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // IMEI
              _buildTextField(
                label: 'IMEI',
                controller: _imeiController,
                icon: Icons.qr_code,
                hint: 'Optionnel',
              ),
              const SizedBox(height: 16),

              // Numéro de série
              _buildTextField(
                label: 'Numéro de série',
                controller: _serialNumberController,
                icon: Icons.numbers,
                hint: 'Optionnel',
              ),
              const SizedBox(height: 16),

              // Description de la panne
              _buildTextField(
                label: 'Description de la panne *',
                controller: _issueDescriptionController,
                icon: Icons.description,
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La description est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Diagnostic
              _buildTextField(
                label: 'Diagnostic',
                controller: _diagnosticController,
                icon: Icons.medical_services,
                hint: 'Optionnel',
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Coût estimé
              _buildTextField(
                label: 'Coût estimé (CFA)',
                controller: _estimatedCostController,
                icon: Icons.money,
                keyboardType: TextInputType.number,
                hint: 'Optionnel',
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (double.tryParse(value) == null) {
                      return 'Entrez un nombre valide';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Statut
              _buildStatusDropdown(),
              const SizedBox(height: 16),

              // Notes
              _buildTextField(
                label: 'Notes',
                controller: _notesController,
                icon: Icons.note,
                hint: 'Optionnel',
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Bouton
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveRepair,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.repairId != null ? 'Mettre à jour' : 'Créer la réparation',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
      ),
    );
  }

  Widget _buildCustomerDropdown(CustomerProvider provider) {
    return DropdownButtonFormField<int>(
      value: _customerId,
      decoration: InputDecoration(
        labelText: 'Client *',
        prefixIcon: const Icon(Icons.person),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
      ),
      items: [
        const DropdownMenuItem<int>(
          value: null,
          child: Text('Sélectionner un client...'),
        ),
        ...provider.customers.map((customer) => DropdownMenuItem<int>(
          value: customer.id,
          child: Text(customer.fullName),
        )),
      ],
      onChanged: (value) {
        setState(() => _customerId = value);
      },
      validator: (value) {
        if (value == null) {
          return 'Sélectionnez un client';
        }
        return null;
      },
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<String>(
      value: _status,
      decoration: InputDecoration(
        labelText: 'Statut',
        prefixIcon: const Icon(Icons.flag),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
      ),
      items: _statuses.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (value) {
        setState(() => _status = value ?? 'received');
      },
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la réparation'),
        content: const Text('Voulez-vous vraiment supprimer cette réparation ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (widget.repairId != null) {
                final success = await context.read<RepairProvider>().deleteRepair(widget.repairId!);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Réparation supprimée avec succès'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(context, true);
                }
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}