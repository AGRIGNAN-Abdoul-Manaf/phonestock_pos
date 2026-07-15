import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../models/product.dart';
import '../../models/category.dart';
import '../../widgets/image_picker_widget.dart';

class ProductFormScreen extends StatefulWidget {
  final int? productId;
  const ProductFormScreen({super.key, this.productId});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _stockQuantityController = TextEditingController();
  final _minStockAlertController = TextEditingController();
  final _taxRateController = TextEditingController();
  
  int? _categoryId;
  int? _brandId;
  bool _isActive = true;
  bool _isLoading = true;
  File? _selectedImage;
  String? _existingImage;

  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      _loadProduct();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadProduct() async {
    try {
      final provider = context.read<ProductProvider>();
      final product = provider.products.firstWhere(
        (p) => p.id == widget.productId,
        orElse: () => throw Exception('Produit non trouvé'),
      );
      
      _nameController.text = product.name;
      _skuController.text = product.sku;
      _barcodeController.text = product.barcode ?? '';
      _descriptionController.text = product.description ?? '';
      _purchasePriceController.text = product.purchasePrice.toString();
      _sellingPriceController.text = product.sellingPrice.toString();
      _stockQuantityController.text = product.stockQuantity.toString();
      _minStockAlertController.text = product.minStockAlert.toString();
      _taxRateController.text = product.taxRate.toString();
      _categoryId = product.categoryId;
      _brandId = product.brandId;
      _isActive = product.isActive;
      _existingImage = product.image;
      
      setState(() => _isLoading = false);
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

  void _onImageSelected(File? image) {
    setState(() {
      _selectedImage = image;
      if (image == null) {
        _existingImage = null;
      }
    });
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une catégorie')),
      );
      return;
    }

    final purchasePrice = double.tryParse(_purchasePriceController.text.trim());
    final sellingPrice = double.tryParse(_sellingPriceController.text.trim());
    
    if (purchasePrice != null && sellingPrice != null && sellingPrice < purchasePrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le prix de vente doit être supérieur au prix d\'achat'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final data = {
      'name': _nameController.text.trim(),
      'sku': _skuController.text.trim(),
      'barcode': _barcodeController.text.trim().isEmpty ? null : _barcodeController.text.trim(),
      'description': _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      'category_id': _categoryId,
      'brand_id': _brandId,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'stock_quantity': int.parse(_stockQuantityController.text.trim()),
      'min_stock_alert': int.parse(_minStockAlertController.text.trim()),
      'tax_rate': double.parse(_taxRateController.text.trim()),
      'is_active': _isActive,
    };

    final provider = context.read<ProductProvider>();
    bool success;

    if (widget.productId != null) {
      success = await provider.updateProduct(widget.productId!, data);
    } else {
      success = await provider.createProduct(data);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.productId != null
              ? '✅ Produit mis à jour avec succès'
              : '✅ Produit créé avec succès'),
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
    final provider = context.watch<ProductProvider>();

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.productId != null ? 'Modifier produit' : 'Nouveau produit'),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productId != null ? 'Modifier produit' : 'Nouveau produit'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (widget.productId != null)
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
              // Image
              ImagePickerWidget(
                label: 'Image du produit',
                initialImage: _existingImage,
                onImageSelected: _onImageSelected,
                required: false,
              ),
              const SizedBox(height: 16),

              // Nom
              _buildTextField(
                label: 'Nom du produit *',
                controller: _nameController,
                icon: Icons.label,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le nom est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // SKU
              _buildTextField(
                label: 'SKU *',
                controller: _skuController,
                icon: Icons.code,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le SKU est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Code-barres
              _buildTextField(
                label: 'Code-barres',
                controller: _barcodeController,
                icon: Icons.qr_code,
                hint: 'Optionnel',
              ),
              const SizedBox(height: 16),

              // Description
              _buildTextField(
                label: 'Description',
                controller: _descriptionController,
                icon: Icons.description,
                maxLines: 3,
                hint: 'Optionnel',
              ),
              const SizedBox(height: 16),

              // Prix
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Prix achat *',
                      controller: _purchasePriceController,
                      icon: Icons.shopping_cart,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Obligatoire';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Entrez un nombre valide';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      label: 'Prix vente *',
                      controller: _sellingPriceController,
                      icon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Obligatoire';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Entrez un nombre valide';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Stock
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Quantité *',
                      controller: _stockQuantityController,
                      icon: Icons.inventory,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Obligatoire';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Entrez un nombre valide';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      label: 'Alerte stock',
                      controller: _minStockAlertController,
                      icon: Icons.warning,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Obligatoire';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Entrez un nombre valide';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // TVA
              _buildTextField(
                label: 'TVA (%)',
                controller: _taxRateController,
                icon: Icons.percent,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Obligatoire';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Entrez un nombre valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Catégorie et Marque
              Row(
                children: [
                  Expanded(
                    child: _buildCategoryDropdown(provider),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildBrandDropdown(provider),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Actif
              Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SwitchListTile(
                  title: const Text('Produit actif'),
                  subtitle: Text(
                    _isActive ? 'Visible dans la boutique' : 'Caché dans la boutique',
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
                  onPressed: _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.productId != null ? 'Mettre à jour' : 'Créer le produit',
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

  Widget _buildCategoryDropdown(ProductProvider provider) {
    return DropdownButtonFormField<int>(
      value: _categoryId,
      decoration: InputDecoration(
        labelText: 'Catégorie *',
        prefixIcon: const Icon(Icons.category),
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
          child: Text('Sélectionner...'),
        ),
        ...provider.categories.map((cat) => DropdownMenuItem<int>(
          value: cat.id,
          child: Text(cat.name),
        )),
      ],
      onChanged: (value) {
        setState(() => _categoryId = value);
      },
      validator: (value) {
        if (value == null) {
          return 'Sélectionnez une catégorie';
        }
        return null;
      },
    );
  }

  Widget _buildBrandDropdown(ProductProvider provider) {
    return DropdownButtonFormField<int>(
      value: _brandId,
      decoration: InputDecoration(
        labelText: 'Marque',
        prefixIcon: const Icon(Icons.branding_watermark),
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
          child: Text('Sélectionner...'),
        ),
        ...provider.brands.map((brand) => DropdownMenuItem<int>(
          value: brand.id,
          child: Text(brand.name),
        )),
      ],
      onChanged: (value) {
        setState(() => _brandId = value);
      },
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le produit'),
        content: const Text('Voulez-vous vraiment supprimer ce produit ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (widget.productId != null) {
                final success = await context.read<ProductProvider>().deleteProduct(widget.productId!);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Produit supprimé avec succès'),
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