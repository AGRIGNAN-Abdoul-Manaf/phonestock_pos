import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/notification_settings_provider.dart';
import '../../providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final notificationProvider = context.watch<NotificationSettingsProvider>();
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
            icon: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveSettings,
            tooltip: 'Sauvegarder',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ✅ Section Apparence
          _buildSectionHeader('Apparence', Icons.palette),
          const SizedBox(height: 8),
          
          _buildSwitchTile(
            icon: Icons.dark_mode_outlined,
            title: 'Mode sombre',
            subtitle: 'Activer le thème sombre',
            value: themeProvider.isDarkMode,
            onChanged: (value) {
              themeProvider.toggleDarkMode(value);
            },
            isDark: isDark,
          ),
          
          _buildSwitchTile(
            icon: Icons.sync_outlined,
            title: 'Thème dynamique',
            subtitle: 'Adapter la couleur au système',
            value: themeProvider.isDynamicTheme,
            onChanged: (value) {
              themeProvider.toggleDynamicTheme(value);
            },
            isDark: isDark,
          ),
          
          const SizedBox(height: 24),
          
          // ✅ Section Notifications
          _buildSectionHeader('Notifications', Icons.notifications_active),
          const SizedBox(height: 8),
          
          _buildSwitchTile(
            icon: Icons.notifications_active_outlined,
            title: 'Notifications',
            subtitle: 'Recevoir des notifications',
            value: notificationProvider.notificationsEnabled,
            onChanged: notificationProvider.toggleNotifications,
            isDark: isDark,
          ),
          
          _buildSwitchTile(
            icon: Icons.volume_up_outlined,
            title: 'Son',
            subtitle: 'Son des notifications',
            value: notificationProvider.soundEnabled,
            onChanged: notificationProvider.toggleSound,
            isDark: isDark,
          ),
          
          _buildSwitchTile(
            icon: Icons.vibration_outlined,
            title: 'Vibration',
            subtitle: 'Vibration des notifications',
            value: notificationProvider.vibrationEnabled,
            onChanged: notificationProvider.toggleVibration,
            isDark: isDark,
          ),
          
          const SizedBox(height: 24),
          
          // ✅ Section Langue
          _buildSectionHeader('Langue', Icons.language),
          const SizedBox(height: 8),
          
          _buildLanguageSelector(notificationProvider.languageCode, isDark),
          
          const SizedBox(height: 24),
          
          // ✅ Section À propos
          _buildSectionHeader('À propos', Icons.info_outline),
          const SizedBox(height: 8),
          
          _buildInfoTile(
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: 'PhoneStock POS v1.0.0',
            isDark: isDark,
          ),
          _buildInfoTile(
            icon: Icons.help_outline,
            title: 'Centre d\'aide',
            subtitle: 'Aide et support',
            onTap: () => _showHelpDialog(),
            isDark: isDark,
          ),
          _buildInfoTile(
            icon: Icons.description_outlined,
            title: 'Conditions d\'utilisation',
            subtitle: 'Lire les conditions',
            onTap: () => _showTermsDialog(),
            isDark: isDark,
          ),
          
          const SizedBox(height: 24),
          
          // ✅ Bouton Réinitialiser
          Center(
            child: TextButton(
              onPressed: _resetSettings,
              child: const Text(
                'Réinitialiser les paramètres',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Section Header
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2563EB), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Paramètres',
            style: TextStyle(
              fontSize: 10,
              color: const Color(0xFF2563EB),
            ),
          ),
        ),
      ],
    );
  }

  // ✅ Switch Tile
  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        secondary: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF2563EB), size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF2563EB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }

  // ✅ Langue Selector
  Widget _buildLanguageSelector(String currentCode, bool isDark) {
    final languages = [
      {'code': 'fr', 'label': 'Français', 'flag': '🇫🇷'},
      {'code': 'en', 'label': 'English', 'flag': '🇬🇧'},
      {'code': 'es', 'label': 'Español', 'flag': '🇪🇸'},
      {'code': 'ar', 'label': 'العربية', 'flag': '🇸🇦'},
    ];

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: languages.map((lang) {
          final isSelected = currentCode == lang['code'];
          return ListTile(
            leading: Text(
              lang['flag']!,
              style: const TextStyle(fontSize: 24),
            ),
            title: Text(
              lang['label']!,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? const Color(0xFF2563EB) : null,
              ),
            ),
            trailing: isSelected
                ? const Icon(Icons.check_circle, color: Color(0xFF2563EB))
                : null,
            onTap: () {
              context.read<NotificationSettingsProvider>().setLanguage(lang['code']!);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Langue changée en ${lang['label']}'),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }

  // ✅ Info Tile
  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    required bool isDark,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.grey, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
        trailing: onTap != null
            ? Icon(Icons.chevron_right, color: Colors.grey.shade400)
            : null,
        onTap: onTap,
      ),
    );
  }

  // ✅ Sauvegarder
  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    
    await Future.delayed(const Duration(seconds: 1));
    
    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Paramètres sauvegardés'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ✅ Réinitialiser les paramètres
  Future<void> _resetSettings() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Réinitialiser'),
        content: const Text('Voulez-vous vraiment réinitialiser tous les paramètres ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await context.read<ThemeProvider>().reset();
      await context.read<NotificationSettingsProvider>().reset();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Paramètres réinitialisés'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  // ✅ Dialog Aide
  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Centre d\'aide'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📞 Contact : +221 77 123 45 67'),
            SizedBox(height: 8),
            Text('📧 Email : support@phonestock.com'),
            SizedBox(height: 8),
            Text('🌐 Site : www.phonestock.com'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  // ✅ Dialog Conditions
  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Conditions d\'utilisation'),
        content: const SingleChildScrollView(
          child: Text(
            'PhoneStock POS est une application de gestion de boutique.\n\n'
            '1. Utilisation : L\'application est destinée à la gestion professionnelle.\n'
            '2. Données : Vos données sont stockées localement sur votre serveur.\n'
            '3. Sécurité : Vous êtes responsable de la sécurité de vos données.\n'
            '4. Support : Un support est disponible en cas de problème.\n\n'
            'Version : 1.0.0',
            style: TextStyle(fontSize: 14),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}