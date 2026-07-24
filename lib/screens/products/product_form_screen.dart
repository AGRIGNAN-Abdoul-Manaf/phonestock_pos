import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  List<File> _additionalImages = [];
  List<String> _existingAdditionalImages = [];

  @override
  void initState() {
    super.initState();
    
    // ✅ Utiliser WidgetsBinding pour éviter setState pendant build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _taxRateController.text = '18';
      _minStockAlertController.text = '5';
      
      if (widget.productId == null) {
        _skuController.text = _generateUniqueSku();
        setState(() => _isLoading = false);
      } else {
        _loadProduct();
      }
    });
  }

  String _generateUniqueSku() {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch.toString().substring(6, 13);
    final random = (100 + (999 - 100) * (now.microsecond / 1000000)).round();
    return 'PRD-${timestamp}-${random.toString().padLeft(3, '0')}';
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
      if (product.images != null) {
        _existingAdditionalImages = product.images!;
      }
      
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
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

  void _addAdditionalImage(File image) {
    setState(() {
      _additionalImages.add(image);
    });
  }

  void _removeAdditionalImage(int index) {
    setState(() {
      if (index < _additionalImages.length) {
        _additionalImages.removeAt(index);
      } else {
        final existingIndex = index - _additionalImages.length;
        if (existingIndex < _existingAdditionalImages.length) {
          _existingAdditionalImages.removeAt(existingIndex);
        }
      }
    });
  }

  String _cleanNumber(String value) {
    return value.replaceAll(RegExp(r'[.,\s]'), '');
  }

  bool _isSkuUnique(String sku) {
    final provider = context.read<ProductProvider>();
    return !provider.products.any(
      (p) => p.sku.toLowerCase() == sku.toLowerCase() && p.id != widget.productId
    );
  }

  Future<void> _saveProduct() async {
    // ✅ Vérifier les champs manquants
    final errors = <String>[];
    if (_nameController.text.trim().isEmpty) errors.add('Nom');
    if (_skuController.text.trim().isEmpty) errors.add('SKU');
    if (_purchasePriceController.text.trim().isEmpty) errors.add('Prix d\'achat');
    if (_sellingPriceController.text.trim().isEmpty) errors.add('Prix de vente');
    if (_stockQuantityController.text.trim().isEmpty) errors.add('Quantité');
    if (_minStockAlertController.text.trim().isEmpty) errors.add('Alerte stock');
    if (_taxRateController.text.trim().isEmpty) errors.add('TVA');
    if (_categoryId == null) errors.add('Catégorie');
    
    if (!_formKey.currentState!.validate()) {
      if (errors.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ Champs manquants: ${errors.join(', ')}'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Veuillez corriger les erreurs dans le formulaire'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une catégorie')),
      );
      return;
    }

    final sku = _skuController.text.trim();
    if (!_isSkuUnique(sku)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Ce SKU existe déjà. Veuillez en choisir un autre.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final purchasePriceStr = _cleanNumber(_purchasePriceController.text);
    final sellingPriceStr = _cleanNumber(_sellingPriceController.text);
    
    final purchasePrice = double.tryParse(purchasePriceStr);
    final sellingPrice = double.tryParse(sellingPriceStr);
    
    if (purchasePrice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un prix d\'achat valide'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (sellingPrice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un prix de vente valide'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (sellingPrice < purchasePrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le prix de vente doit être supérieur au prix d\'achat'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final stockQuantity = int.tryParse(_cleanNumber(_stockQuantityController.text)) ?? 0;
    final minStockAlert = int.tryParse(_cleanNumber(_minStockAlertController.text)) ?? 5;
    final taxRate = double.tryParse(_cleanNumber(_taxRateController.text)) ?? 18.0;

    final barcode = _barcodeController.text.trim();
    if (barcode.isNotEmpty) {
      final provider = context.read<ProductProvider>();
      final barcodeExists = provider.products.any(
        (p) => p.barcode == barcode && p.id != widget.productId
      );
      if (barcodeExists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Ce code-barres existe déjà.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    }

    final Map<String, dynamic> data = {
      'name': _nameController.text.trim(),
      'sku': sku,
      'barcode': barcode.isEmpty ? null : barcode,
      'description': _descriptionController.text.trim().isEmpty 
          ? null 
          : _descriptionController.text.trim(),
      'category_id': _categoryId!,
      'brand_id': _brandId,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'stock_quantity': stockQuantity,
      'min_stock_alert': minStockAlert,
      'tax_rate': taxRate,
      'is_active': _isActive,
    };

    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('📤 ENVOI VERS API:');
    data.forEach((key, value) {
      debugPrint('   $key: $value (${value.runtimeType})');
    });
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    final provider = context.read<ProductProvider>();
    bool success;

    try {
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
        if (mounted) Navigator.pop(context, true);
      } else if (mounted) {
        final errorMsg = provider.error ?? '❌ Erreur lors de la sauvegarde';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg, maxLines: 5),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Erreur: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}', maxLines: 3),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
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
              // Image principale
              ImagePickerWidget(
                label: 'Image du produit',
                initialImage: _existingImage,
                onImageSelected: _onImageSelected,
                required: false,
              ),
              const SizedBox(height: 16),

              _buildAdditionalImagesSection(),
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
                  if (!_isSkuUnique(value)) {
                    return 'Ce SKU existe déjà';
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

              // Prix - avec validation améliorée
              Row(
                children: [
                  Expanded(
                    child: _buildPriceField(
                      label: "Prix d'achat *",
                      controller: _purchasePriceController,
                      icon: Icons.shopping_cart,
                      hint: 'Ex: 650000',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildPriceField(
                      label: 'Prix de vente *',
                      controller: _sellingPriceController,
                      icon: Icons.attach_money,
                      hint: 'Ex: 850000',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Stock
              Row(
                children: [
                  Expanded(
                    child: _buildNumberField(
                      label: 'Quantité *',
                      controller: _stockQuantityController,
                      icon: Icons.inventory,
                      hint: '0',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildNumberField(
                      label: 'Alerte stock',
                      controller: _minStockAlertController,
                      icon: Icons.warning,
                      hint: '5',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // TVA
              _buildNumberField(
                label: 'TVA (%)',
                controller: _taxRateController,
                icon: Icons.percent,
                hint: '18',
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

  // ✅ Champ de prix avec validation améliorée
  Widget _buildPriceField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label est obligatoire';
        }
        final cleaned = _cleanNumber(value);
        if (cleaned.isEmpty || double.tryParse(cleaned) == null) {
          return 'Entrez un nombre valide (ex: 650000)';
        }
        final parsed = double.tryParse(cleaned);
        if (parsed != null && parsed < 0) {
          return 'Le prix doit être supérieur à 0';
        }
        return null;
      },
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
        errorMaxLines: 2,
      ),
    );
  }

  // ✅ Champ de nombre avec validation améliorée
  Widget _buildNumberField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9\s]')),
      ],
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label est obligatoire';
        }
        final cleaned = _cleanNumber(value);
        if (cleaned.isEmpty) {
          return 'Entrez un nombre valide';
        }
        final parsed = int.tryParse(cleaned);
        if (parsed == null) {
          return 'Entrez un nombre entier valide';
        }
        if (parsed < 0) {
          return 'La valeur doit être supérieure ou égale à 0';
        }
        return null;
      },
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
        errorMaxLines: 2,
      ),
    );
  }

  // ✅ Section Images supplémentaires
  Widget _buildAdditionalImagesSection() {
    final allImages = _additionalImages.length + _existingAdditionalImages.length;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Images supplémentaires',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _showImagePickerDialog(),
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('Ajouter'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (allImages > 0)
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: allImages,
              itemBuilder: (context, index) {
                final isExisting = index >= _additionalImages.length;
                final image = isExisting 
                    ? _existingAdditionalImages[index - _additionalImages.length]
                    : _additionalImages[index];
                
                return Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: _getImageProvider(image, isExisting),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 8,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.red,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.close, size: 16, color: Colors.white),
                          onPressed: () => _removeAdditionalImage(index),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          )
        else
          Container(
            height: 60,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'Aucune image supplémentaire',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
      ],
    );
  }

  // ✅ Méthode pour obtenir l'image (Web compatible)
  ImageProvider _getImageProvider(dynamic image, bool isExisting) {
    if (isExisting && image is String) {
      return NetworkImage('http://localhost:8000/storage/$image');
    } else if (!isExisting && image is File) {
      if (kIsWeb) {
        return const AssetImage('assets/placeholder.png');
      } else {
        return FileImage(image);
      }
    }
    return const AssetImage('assets/placeholder.png');
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ajouter une image',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildImageOption(
                    icon: Icons.photo_library,
                    label: 'Galerie',
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                  if (!kIsWeb)
                    _buildImageOption(
                      icon: Icons.camera_alt,
                      label: 'Appareil photo',
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: const Color(0xFF2563EB)),
            const SizedBox(height: 8),
            Text(label),
          ],
        ),
      ),
    );
  }

  // ✅ Texte simple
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
        labelText: 'Marque *',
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
      validator: (value) {
        if (value == null) {
          return 'Sélectionnez une marque';
        }
        return null;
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
                  if (mounted) Navigator.pop(context, true);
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