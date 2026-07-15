import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class PlusMenuScreen extends StatelessWidget {
  const PlusMenuScreen({super.key});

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
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section Gestion
          _buildSectionHeader('Gestion'),
          _buildMenuItem(
            context: context,
            icon: Icons.people_outline,
            iconColor: Colors.blue,
            title: 'Clients',
            subtitle: 'Gérer vos clients',
            onTap: () => _navigateTo(context, '/customers'),
          ),
          _buildMenuItem(
            context: context,
            icon: Icons.local_shipping_outlined,
            iconColor: Colors.orange,
            title: 'Fournisseurs',
            subtitle: 'Gérer vos fournisseurs',
            onTap: () => _navigateTo(context, '/suppliers'),
          ),
          _buildMenuItem(
            context: context,
            icon: Icons.build_outlined,
            iconColor: Colors.purple,
            title: 'Réparations',
            subtitle: 'Suivi des réparations',
            onTap: () => _navigateTo(context, '/repairs'),
          ),
          
          const Divider(height: 24),
          
          // Section Administration (visible uniquement pour admin/manager)
          if (user?.role == 'admin' || user?.role == 'manager') ...[
            _buildSectionHeader('Administration'),
            _buildMenuItem(
              context: context,
              icon: Icons.admin_panel_settings_outlined,
              iconColor: Colors.purple,
              title: 'Administration',
              subtitle: 'Gestion avancée',
              onTap: () => _navigateTo(context, '/admin'),
            ),
            _buildMenuItem(
              context: context,
              icon: Icons.category_outlined,
              iconColor: Colors.green,
              title: 'Catégories',
              subtitle: 'Gérer les catégories',
              onTap: () => _navigateTo(context, '/admin/categories'),
            ),
            _buildMenuItem(
              context: context,
              icon: Icons.people_outline,
              iconColor: Colors.teal,
              title: 'Utilisateurs',
              subtitle: 'Gérer les utilisateurs',
              onTap: () => _navigateTo(context, '/admin/users'),
            ),
            _buildMenuItem(
              context: context,
              icon: Icons.analytics_outlined,
              iconColor: Colors.indigo,
              title: 'Analytique',
              subtitle: 'Statistiques avancées',
              onTap: () => _navigateTo(context, '/analytics'),
            ),
            _buildMenuItem(
              context: context,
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
            context: context,
            icon: Icons.receipt_long_outlined,
            iconColor: Colors.red,
            title: 'Rapports',
            subtitle: 'Voir les rapports',
            onTap: () => _navigateTo(context, '/reports'),
          ),
          _buildMenuItem(
            context: context,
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
            context: context,
            icon: Icons.person_outline,
            iconColor: Colors.blue,
            title: 'Profil',
            subtitle: user?.email ?? 'Voir mon profil',
            onTap: () => _navigateTo(context, '/profile'),
          ),
          _buildMenuItem(
            context: context,
            icon: Icons.notifications_outlined,
            iconColor: Colors.orange,
            title: 'Notifications',
            subtitle: 'Voir vos notifications',
            onTap: () => _navigateTo(context, '/notifications'),
          ),
          _buildMenuItem(
            context: context,
            icon: Icons.settings_outlined,
            iconColor: Colors.grey,
            title: 'Paramètres',
            subtitle: 'Configurer l\'application',
            onTap: () => _navigateTo(context, '/settings'),
          ),
          
          const Divider(height: 24),
          
          // Déconnexion
          _buildMenuItem(
            context: context,
            icon: Icons.logout,
            iconColor: Colors.red,
            title: 'Déconnexion',
            subtitle: 'Se déconnecter',
            onTap: () => _confirmLogout(context),
            isDanger: true,
          ),
          
          const SizedBox(height: 20),
          
          // Version
          Center(
            child: Text(
              'PhoneStock POS v1.0.0',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              ),
            ),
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
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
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
            color: isDanger ? Colors.red : iconColor,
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
            color: isDanger ? Colors.red.shade300 : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.grey,
        ),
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