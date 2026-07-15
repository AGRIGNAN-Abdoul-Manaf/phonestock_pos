import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';

class ProductFiltersDialog extends StatefulWidget {
  final ProductFilters currentFilters;
  
  const ProductFiltersDialog({
    super.key,
    required this.currentFilters,
  });

  @override
  State<ProductFiltersDialog> createState() => _ProductFiltersDialogState();
}

class _ProductFiltersDialogState extends State<ProductFiltersDialog> {
  late TextEditingController _searchController;
  int? _categoryId;
  int? _brandId;
  String? _stockStatus;
  bool? _isActive;
  String? _sortBy;
  String? _sortOrder;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.currentFilters.search ?? '');
    _categoryId = widget.currentFilters.categoryId;
    _brandId = widget.currentFilters.brandId;
    _stockStatus = widget.currentFilters.stockStatus;
    _isActive = widget.currentFilters.isActive;
    _sortBy = widget.currentFilters.sortBy ?? 'created_at';
    _sortOrder = widget.currentFilters.sortOrder ?? 'desc';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final filters = ProductFilters(
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
      categoryId: _categoryId,
      brandId: _brandId,
      stockStatus: _stockStatus,
      isActive: _isActive,
      sortBy: _sortBy,
      sortOrder: _sortOrder,
    );
    
    Navigator.pop(context, filters);
  }

  void _resetFilters() {
    Navigator.pop(context, ProductFilters());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = Provider.of<ProductProvider>(context, listen: false);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filtres', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  TextButton(onPressed: _resetFilters, child: const Text('Réinitialiser')),
                ],
              ),
              const Divider(),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Rechercher',
                  hintText: 'Nom, SKU, code-barres...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
                ),
              ),
              const SizedBox(height: 16),
              _buildCategoryDropdown(provider),
              const SizedBox(height: 16),
              _buildBrandDropdown(provider),
              const SizedBox(height: 16),
              _buildStockStatusDropdown(),
              const SizedBox(height: 16),
              _buildActiveStatusDropdown(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _sortBy,
                      decoration: InputDecoration(
                        labelText: 'Trier par',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'name', child: Text('Nom')),
                        DropdownMenuItem(value: 'created_at', child: Text('Date')),
                        DropdownMenuItem(value: 'selling_price', child: Text('Prix')),
                        DropdownMenuItem(value: 'stock_quantity', child: Text('Stock')),
                      ],
                      onChanged: (value) => setState(() => _sortBy = value),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _sortOrder,
                      decoration: InputDecoration(
                        labelText: 'Ordre',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'asc', child: Text('Croissant')),
                        DropdownMenuItem(value: 'desc', child: Text('Décroissant')),
                      ],
                      onChanged: (value) => setState(() => _sortOrder = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: const Text('Annuler'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _applyFilters,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Appliquer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ Méthode pour la catégorie
  Widget _buildCategoryDropdown(ProductProvider provider) {
    return DropdownButtonFormField<int>(
      value: _categoryId,
      decoration: InputDecoration(
        labelText: 'Catégorie',
        prefixIcon: const Icon(Icons.category),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
      ),
      items: [
        const DropdownMenuItem<int>(value: null, child: Text('Toutes les catégories')),
        ...provider.categories.map((cat) => DropdownMenuItem<int>(
          value: cat.id,
          child: Text(cat.name),
        )),
      ],
      onChanged: (value) => setState(() => _categoryId = value),
    );
  }

  // ✅ Méthode pour la marque
  Widget _buildBrandDropdown(ProductProvider provider) {
    return DropdownButtonFormField<int>(
      value: _brandId,
      decoration: InputDecoration(
        labelText: 'Marque',
        prefixIcon: const Icon(Icons.branding_watermark),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
      ),
      items: [
        const DropdownMenuItem<int>(value: null, child: Text('Toutes les marques')),
        ...provider.brands.map((brand) => DropdownMenuItem<int>(
          value: brand.id,
          child: Text(brand.name),
        )),
      ],
      onChanged: (value) => setState(() => _brandId = value),
    );
  }

  // ✅ Méthode pour le statut de stock
  Widget _buildStockStatusDropdown() {
    final statuses = [
      {'value': null, 'label': 'Tous les stocks'},
      {'value': 'in_stock', 'label': 'En stock'},
      {'value': 'low_stock', 'label': 'Stock faible'},
      {'value': 'out_of_stock', 'label': 'Rupture'},
    ];

    return DropdownButtonFormField<String>(
      value: _stockStatus,
      decoration: InputDecoration(
        labelText: 'Statut stock',
        prefixIcon: const Icon(Icons.inventory),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
      ),
      items: statuses.map((status) => DropdownMenuItem<String>(
        value: status['value'] as String?,
        child: Text(status['label'] as String),
      )).toList(),
      onChanged: (value) => setState(() => _stockStatus = value),
    );
  }

  // ✅ Méthode pour le statut actif
  Widget _buildActiveStatusDropdown() {
    return DropdownButtonFormField<bool>(
      value: _isActive,
      decoration: InputDecoration(
        labelText: 'Statut produit',
        prefixIcon: const Icon(Icons.check_circle),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade50,
      ),
      items: const [
        DropdownMenuItem<bool>(value: null, child: Text('Tous')),
        DropdownMenuItem<bool>(value: true, child: Text('Actifs')),
        DropdownMenuItem<bool>(value: false, child: Text('Inactifs')),
      ],
      onChanged: (value) => setState(() => _isActive = value),
    );
  }
}