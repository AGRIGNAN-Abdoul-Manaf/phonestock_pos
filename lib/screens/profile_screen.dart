import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../../providers/profile_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/profile.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _storeNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  
  bool _isEditing = false;
  bool _isLoading = true;
  bool _isChangingPassword = false;
  bool _isUploading = false;
  
  // Password change controllers
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  final ImagePicker _imagePicker = ImagePicker();
  
  dynamic _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _storeNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final success = await context.read<ProfileProvider>().loadProfile();
    if (success && mounted) {
      final profile = context.read<ProfileProvider>().profile;
      if (profile != null) {
        _nameController.text = profile.name;
        _storeNameController.text = profile.storeName ?? '';
        _emailController.text = profile.email;
        _phoneController.text = profile.phone ?? '';
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      
      if (image != null) {
        if (kIsWeb) {
          setState(() => _selectedImage = image);
          await _saveProfilePhoto(image);
        } else {
          final File file = File(image.path);
          setState(() => _selectedImage = file);
          await _saveProfilePhoto(file);
        }
      }
    } catch (e) {
      print('❌ Erreur sélection image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors du choix de l\'image'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveProfilePhoto(dynamic image) async {
    try {
      setState(() => _isUploading = true);
      
      final token = await ApiService().getToken();
      
      if (token == null) {
        throw Exception('Non authentifié');
      }
      
      print('📤 [Profile] Upload direct de la photo...');
      
      final uri = Uri.parse('http://192.168.1.75:8000/api/profile/upload-photo');
      final request = http.MultipartRequest('POST', uri);
      
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';
      
      if (kIsWeb) {
        if (image is XFile) {
          final bytes = await image.readAsBytes();
          final multipartFile = http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: image.name,
          );
          request.files.add(multipartFile);
          print('✅ [Profile] Fichier web ajouté: ${image.name} (${bytes.length} bytes)');
        } else {
          throw Exception('Format d\'image non supporté sur web');
        }
      } else {
        if (image is File) {
          final multipartFile = await http.MultipartFile.fromPath('file', image.path);
          request.files.add(multipartFile);
          print('✅ [Profile] Fichier mobile ajouté: ${image.path}');
        } else if (image is XFile) {
          final file = File(image.path);
          final multipartFile = await http.MultipartFile.fromPath('file', file.path);
          request.files.add(multipartFile);
          print('✅ [Profile] Fichier mobile ajouté: ${file.path}');
        } else {
          throw Exception('Format d\'image non supporté sur mobile');
        }
      }
      
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Timeout: Le serveur ne répond pas');
        },
      );
      
      final response = await http.Response.fromStream(streamedResponse);
      print('📥 [Profile] Status: ${response.statusCode}');
      print('📥 [Profile] Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.containsKey('data') || data.containsKey('success')) {
          await _loadProfile();
          setState(() => _selectedImage = null);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Photo de profil mise à jour'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception(data['message'] ?? 'Erreur lors de l\'upload');
        }
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Erreur ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [Profile] Erreur upload: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'name': _nameController.text.trim(),
      'store_name': _storeNameController.text.trim(),
      'phone': _phoneController.text.trim(),
    };

    final provider = context.read<ProfileProvider>();
    final success = await provider.updateProfile(data);
    if (success && mounted) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Profil mis à jour avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Erreur'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _changePassword() async {
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Les mots de passe ne correspondent pas'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final provider = context.read<ProfileProvider>();
    final success = await provider.changePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
      newPasswordConfirmation: _confirmPasswordController.text,
    );

    if (success && mounted) {
      setState(() {
        _isChangingPassword = false;
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Mot de passe changé avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Erreur'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le compte'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Cette action est irréversible. Voulez-vous vraiment supprimer votre compte ?',
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirmez votre mot de passe',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {},
            ),
          ],
        ),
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
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fonctionnalité à venir'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final profile = provider.profile;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profil'),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: _isEditing ? const Text('Modifier le profil') : const Text('Profil'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (!_isEditing && !_isChangingPassword)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (_isEditing || _isChangingPassword)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _isEditing = false;
                  _isChangingPassword = false;
                });
                _loadProfile();
              },
            ),
          if (_isUploading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Photo de profil
            _buildProfilePhoto(profile, isDark),
            const SizedBox(height: 24),

            // Formulaire
            if (_isEditing)
              _buildEditForm(provider, isDark)
            else if (_isChangingPassword)
              _buildPasswordForm(provider, isDark)
            else
              _buildProfileInfo(profile, isDark),

            const SizedBox(height: 24),

            // Actions
            if (!_isEditing && !_isChangingPassword)
              _buildActions(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePhoto(Profile? profile, bool isDark) {
    final imageUrl = profile?.profilePhotoUrl;
    
    print('📸 [Profile] URL de la photo: $imageUrl');

    return Stack(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: Colors.grey.shade300,
          child: imageUrl != null && imageUrl.isNotEmpty
              ? ClipOval(
                  child: Image.network(
                    imageUrl,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      print('❌ [Profile] Erreur chargement image: $error');
                      return Text(
                        profile?.initials ?? 'U',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                          ),
                        ),
                      );
                    },
                  ),
                )
              : Text(
                  profile?.initials ?? 'U',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark ? Colors.grey.shade900 : Colors.white,
                width: 3,
              ),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.camera_alt,
                size: 20,
                color: Colors.white,
              ),
              onPressed: _isUploading ? null : _pickImage,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditForm(ProfileProvider provider, bool isDark) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _buildTextField(
            label: 'Nom complet',
            controller: _nameController,
            icon: Icons.person,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le nom est obligatoire';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Nom de la boutique',
            controller: _storeNameController,
            icon: Icons.store,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le nom de la boutique est obligatoire';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Téléphone',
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
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.isSaving ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: provider.isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Enregistrer',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordForm(ProfileProvider provider, bool isDark) {
    return Column(
      children: [
        _buildTextField(
          label: 'Mot de passe actuel',
          controller: _currentPasswordController,
          icon: Icons.lock,
          obscureText: _obscureCurrentPassword,
          onToggleObscure: () {
            setState(() => _obscureCurrentPassword = !_obscureCurrentPassword);
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Le mot de passe actuel est obligatoire';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Nouveau mot de passe',
          controller: _newPasswordController,
          icon: Icons.lock_outline,
          obscureText: _obscureNewPassword,
          onToggleObscure: () {
            setState(() => _obscureNewPassword = !_obscureNewPassword);
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Le nouveau mot de passe est obligatoire';
            }
            if (value.length < 8) {
              return 'Minimum 8 caractères';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Confirmer le mot de passe',
          controller: _confirmPasswordController,
          icon: Icons.lock_outline,
          obscureText: _obscureConfirmPassword,
          onToggleObscure: () {
            setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'La confirmation est obligatoire';
            }
            if (value != _newPasswordController.text) {
              return 'Les mots de passe ne correspondent pas';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: provider.isSaving ? null : _changePassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: provider.isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Changer le mot de passe',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileInfo(Profile? profile, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildInfoRow('Nom', profile?.name ?? 'N/A', Icons.person),
          const Divider(),
          _buildInfoRow('Boutique', profile?.storeName ?? 'N/A', Icons.store),
          const Divider(),
          _buildInfoRow('Email', profile?.email ?? 'N/A', Icons.email),
          const Divider(),
          _buildInfoRow('Téléphone', profile?.phone ?? 'N/A', Icons.phone),
          const Divider(),
          _buildInfoRow('Rôle', profile?.role ?? 'user', Icons.badge),
          const Divider(),
          _buildInfoRow(
            'Membre depuis',
            profile?.createdAt != null 
                ? _formatDate(profile!.createdAt) 
                : 'N/A',
            Icons.calendar_today,
          ),
          if (profile?.lastLoginAt != null) ...[
            const Divider(),
            _buildInfoRow(
              'Dernière connexion',
              _formatDateTime(profile!.lastLoginAt!),
              Icons.login,
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} ${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool obscureText = false,
    VoidCallback? onToggleObscure,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: onToggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscureText ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: onToggleObscure,
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
      ),
    );
  }

  Widget _buildActions(bool isDark) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _isChangingPassword = true),
            icon: const Icon(Icons.lock_outline),
            label: const Text('Changer le mot de passe'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: const Color(0xFF2563EB)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Déconnexion'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _confirmDeleteAccount,
          style: TextButton.styleFrom(
            foregroundColor: Colors.red.shade400,
          ),
          child: const Text('Supprimer mon compte'),
        ),
      ],
    );
  }
}