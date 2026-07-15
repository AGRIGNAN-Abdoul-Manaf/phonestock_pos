import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/warranty_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/customer_provider.dart';
import '../../models/warranty.dart';

class WarrantyFormScreen extends StatefulWidget {
  final int? warrantyId;
  const WarrantyFormScreen({super.key, this.warrantyId});

  @override
  State<WarrantyFormScreen> createState() => _WarrantyFormScreenState();
}

class _WarrantyFormScreenState extends State<WarrantyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _purchaseDateController = TextEditingController();
  final _durationController = TextEditingController();
  final _termsController = TextEditingController();
  
  int? _productId;
  int? _customerId;
  int? _saleId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.warrantyId != null) {
      _loadWarranty();
    } else {
      _purchaseDateController.text = DateTime.now().toIso8601String().substring(0, 10);
      _durationController.text = '12';
      _isLoading = false;
    }
  }

  Future<void> _loadWarranty() async {
    try {
      final provider = context.read<WarrantyProvider>();
      final warranty = provider.warranties.firstWhere(
        (w) => w.id == widget.warrantyId,
        orElse: () => throw Exception('Garantie non trouvée'),
      );
      
      _productId = warranty.productId;
      _customerId = warranty.customerId;
      _saleId = warranty.saleId;
      _purchaseDateController.text = warranty.purchaseDate.toIso8601String().substring(0, 10);
      _durationController.text = warranty.durationMonths.toString();
      _termsController.text = warranty.terms ?? '';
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _purchaseDateController.text = picked.toIso8601String().substring(0, 10);
      });
    }
  }

  Future<void> _saveWarranty() async {
    if (!_formKey.currentState!.validate()) return;

    if (_productId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un produit'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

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
      'product_id': _productId,
      'customer_id': _customerId,
      'sale_id': _saleId,
      'purchase_date': _purchaseDateController.text,
      'duration_months': int.parse(_durationController.text),
      'terms': _termsController.text.trim().isEmpty ? null : _termsController.text.trim(),
    };

    final provider = context.read<WarrantyProvider>();
    bool success;

    if (widget.warrantyId != null) {
      success = await provider.updateWarranty(widget.warrantyId!, data);
    } else {
      success = await provider.createWarranty(data);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.warrantyId != null
              ? '✅ Garantie mise à jour avec succès'
              : '✅ Garantie créée avec succès'),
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
    final productProvider = context.watch<ProductProvider>();
    final customerProvider = context.watch<CustomerProvider>();

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.warrantyId != null ? 'Modifier garantie' : 'Nouvelle garantie'),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.warrantyId != null ? 'Modifier garantie' : 'Nouvelle garantie'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (widget.warrantyId != null)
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
              // Produit
              _buildProductDropdown(productProvider),
              const SizedBox(height: 16),

              // Client
              _buildCustomerDropdown(customerProvider),
              const SizedBox(height: 16),

              // Date d'achat
              _buildDateField(),
              const SizedBox(height: 16),

              // Durée
              _buildTextField(
                label: 'Durée (mois) *',
                controller: _durationController,
                icon: Icons.timer,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La durée est obligatoire';
                  }
                  if (int.tryParse(value) == null || int.parse(value) < 1) {
                    return 'Entrez un nombre valide (minimum 1)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Conditions
              _buildTextField(
                label: 'Conditions',
                controller: _termsController,
                icon: Icons.description,
                hint: 'Optionnel',
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Bouton
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveWarranty,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.warrantyId != null ? 'Mettre à jour' : 'Créer la garantie',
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

  Widget _buildDateField() {
    return TextFormField(
      controller: _purchaseDateController,
      readOnly: true,
      decoration: InputDecoration(
        labelText: 'Date d\'achat *',
        prefixIcon: const Icon(Icons.calendar_today),
        suffixIcon: IconButton(
          icon: const Icon(Icons.event),
          onPressed: () => _selectDate(context),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'La date d\'achat est obligatoire';
        }
        return null;
      },
    );
  }

  Widget _buildProductDropdown(ProductProvider provider) {
    return DropdownButtonFormField<int>(
      value: _productId,
      decoration: InputDecoration(
        labelText: 'Produit *',
        prefixIcon: const Icon(Icons.inventory_2),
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
          child: Text('Sélectionner un produit...'),
        ),
        ...provider.products.map((product) => DropdownMenuItem<int>(
          value: product.id,
          child: Text(product.name),
        )),
      ],
      onChanged: (value) {
        setState(() => _productId = value);
      },
      validator: (value) {
        if (value == null) {
          return 'Sélectionnez un produit';
        }
        return null;
      },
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

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la garantie'),
        content: const Text('Voulez-vous vraiment supprimer cette garantie ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (widget.warrantyId != null) {
                final success = await context.read<WarrantyProvider>().deleteWarranty(widget.warrantyId!);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Garantie supprimée avec succès'),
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