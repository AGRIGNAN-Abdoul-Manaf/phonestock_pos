import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _notifications = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    // Charger les préférences depuis SharedPreferences
    // Pour l'exemple, on utilise des valeurs par défaut
  }

  void _saveSettings() {
    // Sauvegarder les préférences
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Paramètres sauvegardés'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section Apparence
          _buildSectionHeader('Apparence'),
          _buildSwitchTile(
            icon: Icons.dark_mode_outlined,
            title: 'Mode sombre',
            subtitle: 'Activer le thème sombre',
            value: _darkMode,
            onChanged: (value) {
              setState(() => _darkMode = value);
              // Changer le thème
            },
          ),
          _buildSwitchTile(
            icon: Icons.palette_outlined,
            title: 'Thème dynamique',
            subtitle: 'Adapter la couleur au système',
            value: true,
            onChanged: (value) {},
          ),
          
          const Divider(height: 24),
          
          // Section Notifications
          _buildSectionHeader('Notifications'),
          _buildSwitchTile(
            icon: Icons.notifications_active_outlined,
            title: 'Notifications',
            subtitle: 'Recevoir des notifications',
            value: _notifications,
            onChanged: (value) => setState(() => _notifications = value),
          ),
          _buildSwitchTile(
            icon: Icons.volume_up_outlined,
            title: 'Son',
            subtitle: 'Son des notifications',
            value: _soundEnabled,
            onChanged: (value) => setState(() => _soundEnabled = value),
          ),
          _buildSwitchTile(
            icon: Icons.vibration_outlined,
            title: 'Vibration',
            subtitle: 'Vibration des notifications',
            value: _vibrationEnabled,
            onChanged: (value) => setState(() => _vibrationEnabled = value),
          ),
          
          const Divider(height: 24),
          
          // Section Langue
          _buildSectionHeader('Langue'),
          _buildMenuItem(
            icon: Icons.language_outlined,
            title: 'Langue',
            subtitle: 'Français',
            onTap: () {
              // Ouvrir le sélecteur de langue
            },
          ),
          
          const Divider(height: 24),
          
          // Section À propos
          _buildSectionHeader('À propos'),
          _buildMenuItem(
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: 'PhoneStock POS v1.0.0',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.help_outline,
            title: 'Centre d\'aide',
            subtitle: 'Aide et support',
            onTap: () {
              // Ouvrir le centre d'aide
            },
          ),
          _buildMenuItem(
            icon: Icons.description_outlined,
            title: 'Conditions d\'utilisation',
            subtitle: 'Lire les conditions',
            onTap: () {},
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

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: SwitchListTile(
        secondary: Icon(icon, color: const Color(0xFF2563EB)),
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF2563EB),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF2563EB)),
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}