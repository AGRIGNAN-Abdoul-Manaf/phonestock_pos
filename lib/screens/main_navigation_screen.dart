import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'dashboard_screen.dart';
import 'products/product_list_screen.dart';
import 'pos/pos_screen.dart';
import 'stock/stock_list_screen.dart';
import 'customers/customer_list_screen.dart';
import 'suppliers/supplier_list_screen.dart';
import 'repairs/repair_list_screen.dart';
import 'profile/profile_screen.dart';
import 'settings/settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // Liste des écrans principaux
  final List<Widget> _screens = [
    const DashboardScreen(),
    const ProductListScreen(),
    const PosScreen(),
    const StockListScreen(),
    const _MoreMenuScreen(), // Écran "Plus"
  ];

  // Navigation avec BottomNavigationBar
  final List<BottomNavigationBarItem> _bottomNavItems = const [
    BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home),
      label: 'Accueil',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.inventory_2_outlined),
      activeIcon: Icon(Icons.inventory_2),
      label: 'Produits',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.shopping_cart_outlined),
      activeIcon: Icon(Icons.shopping_cart),
      label: 'Ventes',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.inventory_outlined),
      activeIcon: Icon(Icons.inventory),
      label: 'Stock',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.more_horiz),
      activeIcon: Icon(Icons.more_horiz),
      label: 'Plus',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? Colors.grey.shade900 : Colors.white,
        selectedItemColor: const Color(0xFF2563EB),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        elevation: 8,
        items: _bottomNavItems,
      ),
    );
  }
}

// ============================================
// ÉCRAN "PLUS" AVEC LE MENU
// ============================================
class _MoreMenuScreen extends StatelessWidget {
  const _MoreMenuScreen();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plus'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section Gestion
          _buildSectionHeader('Gestion'),
          _buildMenuItem(
            icon: Icons.people_outline,
            iconColor: Colors.blue,
            title: 'Clients',
            subtitle: 'Gérer vos clients',
            onTap: () => _navigateTo(context, '/customers'),
          ),
          _buildMenuItem(
            icon: Icons.local_shipping_outlined,
            iconColor: Colors.orange,
            title: 'Fournisseurs',
            subtitle: 'Gérer vos fournisseurs',
            onTap: () => _navigateTo(context, '/suppliers'),
          ),
          _buildMenuItem(
            icon: Icons.build_outlined,
            iconColor: Colors.purple,
            title: 'Réparations',
            subtitle: 'Suivi des réparations',
            onTap: () => _navigateTo(context, '/repairs'),
          ),
          
          const Divider(height: 24),
          
          // Section Administration (visible uniquement pour admin)
          if (user?.role == 'admin' || user?.role == 'manager') ...[
            _buildSectionHeader('Administration'),
            _buildMenuItem(
              icon: Icons.admin_panel_settings_outlined,
              iconColor: Colors.purple,
              title: 'Administration',
              subtitle: 'Gestion avancée',
              onTap: () => _navigateTo(context, '/admin'),
            ),
            _buildMenuItem(
              icon: Icons.category_outlined,
              iconColor: Colors.green,
              title: 'Catégories',
              subtitle: 'Gérer les catégories',
              onTap: () => _navigateTo(context, '/admin/categories'),
            ),
            _buildMenuItem(
              icon: Icons.people_outline,
              iconColor: Colors.teal,
              title: 'Utilisateurs',
              subtitle: 'Gérer les utilisateurs',
              onTap: () => _navigateTo(context, '/admin/users'),
            ),
            _buildMenuItem(
              icon: Icons.analytics_outlined,
              iconColor: Colors.indigo,
              title: 'Analytique',
              subtitle: 'Statistiques avancées',
              onTap: () => _navigateTo(context, '/analytics'),
            ),
            _buildMenuItem(
              icon: Icons.backup_outlined,
              iconColor: Colors.brown,
              title: 'Sauvegardes',
              subtitle: 'Sauvegarder vos données',
              onTap: () => _navigateTo(context, '/backup'),
            ),
          ],
          
          const Divider(height: 24),
          
          // Section Rapports
          _buildSectionHeader('Rapports'),
          _buildMenuItem(
            icon: Icons.receipt_long_outlined,
            iconColor: Colors.red,
            title: 'Rapports',
            subtitle: 'Voir les rapports',
            onTap: () => _navigateTo(context, '/reports'),
          ),
          _buildMenuItem(
            icon: Icons.verified_outlined,
            iconColor: Colors.cyan,
            title: 'Garanties',
            subtitle: 'Gérer les garanties',
            onTap: () => _navigateTo(context, '/warranties'),
          ),
          
          const Divider(height: 24),
          
          // Section Compte
          _buildSectionHeader('Compte'),
          _buildMenuItem(
            icon: Icons.person_outline,
            iconColor: Colors.blue,
            title: 'Profil',
            subtitle: user?.email ?? 'Voir mon profil',
            onTap: () => _navigateTo(context, '/profile'),
          ),
          _buildMenuItem(
            icon: Icons.notifications_outlined,
            iconColor: Colors.orange,
            title: 'Notifications',
            subtitle: 'Voir vos notifications',
            onTap: () => _navigateTo(context, '/notifications'),
            badge: '3', // Exemple de badge
          ),
          _buildMenuItem(
            icon: Icons.settings_outlined,
            iconColor: Colors.grey,
            title: 'Paramètres',
            subtitle: 'Configurer l\'application',
            onTap: () => _navigateTo(context, '/settings'),
          ),
          
          const Divider(height: 24),
          
          // Déconnexion
          _buildMenuItem(
            icon: Icons.logout,
            iconColor: Colors.red,
            title: 'Déconnexion',
            subtitle: 'Se déconnecter',
            onTap: () => _confirmLogout(context),
            isDanger: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? badge,
    bool isDanger = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDanger ? Colors.red : null,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDanger ? Colors.red.shade300 : Colors.grey.shade600,
          ),
        ),
        trailing: badge != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  void _navigateTo(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}