import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/supplier_provider.dart';
import '../../models/supplier.dart';

class SupplierFormScreen extends StatefulWidget {
  final int? supplierId;
  const SupplierFormScreen({super.key, this.supplierId});

  @override
  State<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends State<SupplierFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _taxNumberController = TextEditingController();
  final _notesController = TextEditingController();
  
  bool _isActive = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.supplierId != null) {
      _loadSupplier();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadSupplier() async {
    try {
      final provider = context.read<SupplierProvider>();
      final supplier = provider.suppliers.firstWhere(
        (s) => s.id == widget.supplierId,
        orElse: () => throw Exception('Fournisseur non trouvé'),
      );
      
      _nameController.text = supplier.name;
      _contactPersonController.text = supplier.contactPerson ?? '';
      _emailController.text = supplier.email ?? '';
      _phoneController.text = supplier.phone;
      _addressController.text = supplier.address ?? '';
      _cityController.text = supplier.city ?? '';
      _countryController.text = supplier.country ?? '';
      _taxNumberController.text = supplier.taxNumber ?? '';
      _notesController.text = supplier.notes ?? '';
      _isActive = supplier.isActive;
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

  Future<void> _saveSupplier() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'name': _nameController.text.trim(),
      'contact_person': _contactPersonController.text.trim().isEmpty 
          ? null 
          : _contactPersonController.text.trim(),
      'email': _emailController.text.trim().isEmpty 
          ? null 
          : _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'address': _addressController.text.trim().isEmpty 
          ? null 
          : _addressController.text.trim(),
      'city': _cityController.text.trim().isEmpty 
          ? null 
          : _cityController.text.trim(),
      'country': _countryController.text.trim().isEmpty 
          ? null 
          : _countryController.text.trim(),
      'tax_number': _taxNumberController.text.trim().isEmpty 
          ? null 
          : _taxNumberController.text.trim(),
      'notes': _notesController.text.trim().isEmpty 
          ? null 
          : _notesController.text.trim(),
      'is_active': _isActive,
    };

    final provider = context.read<SupplierProvider>();
    bool success;

    if (widget.supplierId != null) {
      success = await provider.updateSupplier(widget.supplierId!, data);
    } else {
      success = await provider.createSupplier(data);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.supplierId != null
              ? '✅ Fournisseur mis à jour avec succès'
              : '✅ Fournisseur créé avec succès'),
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

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.supplierId != null ? 'Modifier fournisseur' : 'Nouveau fournisseur'),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.supplierId != null ? 'Modifier fournisseur' : 'Nouveau fournisseur'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (widget.supplierId != null)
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
              // Nom
              _buildTextField(
                label: 'Nom *',
                controller: _nameController,
                icon: Icons.business,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le nom est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Contact
              _buildTextField(
                label: 'Personne à contacter',
                controller: _contactPersonController,
                icon: Icons.person,
                hint: 'Optionnel',
              ),
              const SizedBox(height: 16),

              // Email
              _buildTextField(
                label: 'Email',
                controller: _emailController,
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                hint: 'Optionnel',
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return 'Email invalide';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Téléphone
              _buildTextField(
                label: 'Téléphone *',
                controller: _phoneController,
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le téléphone est obligatoire';
                  }
                  if (value.length < 8) {
                    return 'Numéro invalide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Adresse
              _buildTextField(
                label: 'Adresse',
                controller: _addressController,
                icon: Icons.location_on,
                hint: 'Optionnel',
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Ville et Pays
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Ville',
                      controller: _cityController,
                      icon: Icons.location_city,
                      hint: 'Optionnel',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      label: 'Pays',
                      controller: _countryController,
                      icon: Icons.public,
                      hint: 'Optionnel',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // TVA
              _buildTextField(
                label: 'Numéro de TVA',
                controller: _taxNumberController,
                icon: Icons.receipt,
                hint: 'Optionnel',
              ),
              const SizedBox(height: 16),

              // Notes
              _buildTextField(
                label: 'Notes',
                controller: _notesController,
                icon: Icons.note,
                hint: 'Optionnel',
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Actif
              Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SwitchListTile(
                  title: const Text('Fournisseur actif'),
                  subtitle: Text(
                    _isActive ? 'Peut être utilisé' : 'Désactivé',
                    style: TextStyle(
                      fontSize: 12,
                      color: _isActive ? Colors.green : Colors.red,
                    ),
                  ),
                  value: _isActive,
                  onChanged: (value) {
                    setState(() => _isActive = value);
                  },
                  activeColor: const Color(0xFF2563EB),
                ),
              ),
              const SizedBox(height: 24),

              // Bouton
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveSupplier,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.supplierId != null ? 'Mettre à jour' : 'Créer le fournisseur',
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

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le fournisseur'),
        content: const Text('Voulez-vous vraiment supprimer ce fournisseur ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (widget.supplierId != null) {
                final success = await context.read<SupplierProvider>().deleteSupplier(widget.supplierId!);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Fournisseur supprimé avec succès'),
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