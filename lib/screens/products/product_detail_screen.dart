import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../models/product.dart';
import 'product_form_screen.dart';
import 'product_history_tab.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  Product? _product;
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadProduct();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProduct() async {
    try {
      final provider = context.read<ProductProvider>();
      final product = provider.products.firstWhere(
        (p) => p.id == widget.productId,
        orElse: () => throw Exception('Produit non trouvé'),
      );
      setState(() {
        _product = product;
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Détails du produit'),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_product == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Détails du produit'),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text('Produit non trouvé')),
      );
    }

    final product = _product!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du produit'),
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
                  builder: (context) => ProductFormScreen(productId: product.id),
                ),
              ).then((_) => _loadProduct());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildImageGallery(product),
          Expanded(
            child: Column(
              children: [
                TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'Informations', icon: Icon(Icons.info)),
                    Tab(text: 'Historique', icon: Icon(Icons.history)),
                  ],
                  labelColor: const Color(0xFF2563EB),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF2563EB),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildInfoTab(product),
                      ProductHistoryTab(productId: product.id),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGallery(Product product) {
    final List<String> images = [];
    
    if (product.image != null) {
      images.add('http://localhost:8000/storage/${product.image}');
    }
    
    if (product.images != null && product.images!.isNotEmpty) {
      for (var img in product.images!) {
        if (!images.contains('http://localhost:8000/storage/$img')) {
          images.add('http://localhost:8000/storage/$img');
        }
      }
    }

    if (images.isEmpty) {
      return Container(
        height: 200,
        width: double.infinity,
        color: Colors.grey.shade200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(
                'Aucune image',
                style: TextStyle(color: Colors.grey.shade400),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: 200,
      color: Colors.grey.shade900,
      child: PageView.builder(
        itemCount: images.length,
        itemBuilder: (context, index) {
          return Image.network(
            images[index],
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey.shade800,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text(
                        'Image non disponible',
                        style: TextStyle(color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoTab(Product product) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            children: [
              Text(
                'SKU: ${product.sku}',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              if (product.barcode != null)
                Text(
                  'Code: ${product.barcode}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: product.stockStatusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: product.stockStatusColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  product.stockQuantity <= 0
                      ? Icons.warning_amber
                      : product.stockQuantity <= product.minStockAlert
                          ? Icons.warning
                          : Icons.check_circle,
                  color: product.stockStatusColor,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  '${product.stockStatus} (${product.stockQuantity} unités)',
                  style: TextStyle(color: product.stockStatusColor, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _buildInfoCard('Prix achat', '${product.purchasePrice.toStringAsFixed(0)} CFA', Icons.shopping_cart, Colors.orange),
              _buildInfoCard('Prix vente', '${product.sellingPrice.toStringAsFixed(0)} CFA', Icons.attach_money, Colors.green),
              _buildInfoCard('TVA', '${product.taxRate}%', Icons.percent, Colors.purple),
              _buildInfoCard('Stock minimum', product.minStockAlert.toString(), Icons.warning, Colors.red),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              if (product.categoryName != null)
                Chip(label: Text(product.categoryName!), backgroundColor: Colors.blue.shade100),
              if (product.brandName != null)
                Chip(label: Text(product.brandName!), backgroundColor: Colors.grey.shade200),
              Chip(
                label: Text(product.isActive ? 'Actif' : 'Inactif'),
                backgroundColor: product.isActive ? Colors.green.shade100 : Colors.red.shade100,
              ),
            ],
          ),
          if (product.description != null) ...[
            const SizedBox(height: 16),
            const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(product.description!),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}