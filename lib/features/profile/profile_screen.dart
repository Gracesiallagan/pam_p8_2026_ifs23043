// lib/features/profile/profile_screen.dart

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/top_app_bar_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ── Edit Profile ─────────────────────────────
  final _profileFormKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  bool _isUpdatingProfile = false;

  // ── Change Password ──────────────────────────
  final _passwordFormKey = GlobalKey<FormState>();
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _isUpdatingPassword = false;
  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  // ── Photo ─────────────────────────────────────
  Uint8List? _previewBytes;
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUser());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final authProvider = context.read<AuthProvider>();
    final token = authProvider.authToken ?? '';
    await authProvider.fetchMe(authToken: token);
    if (!mounted) return;
    final user = authProvider.user;
    if (user != null) {
      _nameCtrl.text = user.name;
      _usernameCtrl.text = user.username;
    }
  }

  // ── Pick & Upload Photo ───────────────────────
  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 80, maxWidth: 1024);
    if (picked == null || !mounted) return;

    final bytes = await picked.readAsBytes();
    setState(() => _previewBytes = bytes);

    setState(() => _isUploadingPhoto = true);
    final authProvider = context.read<AuthProvider>();
    final token = authProvider.authToken ?? '';

    // ✅ Uses Uint8List for cross-platform support (Web, Android, iOS)
    final success = await authProvider.updatePhoto(
      authToken: token,
      imageBytes: bytes,
      filename: picked.name,
    );

    if (!mounted) return;
    setState(() => _isUploadingPhoto = false);

    if (success) {
      await authProvider.fetchMe(authToken: token);
      showAppSnackBar(context,
          message: 'Foto profil berhasil diperbarui.',
          type: SnackBarType.success);
    } else {
      setState(() => _previewBytes = null);
      showAppSnackBar(context,
          message: authProvider.errorMessage, type: SnackBarType.error);
    }
  }

  // ── Update Profile Info ───────────────────────
  Future<void> _updateProfile() async {
    if (!_profileFormKey.currentState!.validate()) return;
    setState(() => _isUpdatingProfile = true);

    final authProvider = context.read<AuthProvider>();
    final token = authProvider.authToken ?? '';
    final success = await authProvider.updateMe(
      authToken: token,
      name: _nameCtrl.text.trim(),
      username: _usernameCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isUpdatingProfile = false);

    if (success) {
      await authProvider.fetchMe(authToken: token);
      showAppSnackBar(context,
          message: 'Profil berhasil diperbarui.',
          type: SnackBarType.success);
    } else {
      showAppSnackBar(context,
          message: authProvider.errorMessage, type: SnackBarType.error);
    }
  }

  // ── Change Password ───────────────────────────
  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    setState(() => _isUpdatingPassword = true);

    final authProvider = context.read<AuthProvider>();
    final token = authProvider.authToken ?? '';
    final success = await authProvider.updatePassword(
      authToken: token,
      password: _currentPasswordCtrl.text,
      newPassword: _newPasswordCtrl.text,
    );

    if (!mounted) return;
    setState(() => _isUpdatingPassword = false);

    if (success) {
      _currentPasswordCtrl.clear();
      _newPasswordCtrl.clear();
      _confirmPasswordCtrl.clear();
      showAppSnackBar(context,
          message: 'Kata sandi berhasil diubah.',
          type: SnackBarType.success);
    } else {
      showAppSnackBar(context,
          message: authProvider.errorMessage, type: SnackBarType.error);
    }
  }

  // ── Logout ────────────────────────────────────
  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(d).pop(false),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(d).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final token = context.read<AuthProvider>().authToken ?? '';
      await context.read<AuthProvider>().logout(authToken: token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: const TopAppBarWidget(title: 'Profil Saya'),
      body: RefreshIndicator(
        onRefresh: _loadUser,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Avatar Section ────────────────────
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: colorScheme.outlineVariant, width: 2),
                    ),
                    child: ClipOval(
                      child: _isUploadingPhoto
                          ? const Center(child: CircularProgressIndicator())
                          : _previewBytes != null
                      // ✅ Image.memory for cross-platform preview
                          ? Image.memory(_previewBytes!,
                          fit: BoxFit.cover)
                          : user?.urlPhoto != null
                          ? Image.network(user!.urlPhoto!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _avatarPlaceholder(
                                  colorScheme, user.name))
                          : _avatarPlaceholder(
                          colorScheme, user?.name ?? '?'),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _isUploadingPhoto ? null : _pickPhoto,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: colorScheme.surface, width: 2),
                        ),
                        child: Icon(Icons.camera_alt,
                            size: 16, color: colorScheme.onPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                user?.name ?? '—',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Center(
              child: Text(
                '@${user?.username ?? '—'}',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: colorScheme.outline),
              ),
            ),
            const SizedBox(height: 24),

            // ── Edit Profile Card ──────────────────
            _SectionCard(
              title: 'Informasi Akun',
              icon: Icons.person_outline_rounded,
              child: Form(
                key: _profileFormKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama',
                        prefixIcon: Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                      (v == null || v.trim().isEmpty)
                          ? 'Nama tidak boleh kosong.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _usernameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(Icons.alternate_email_rounded),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                      (v == null || v.trim().isEmpty)
                          ? 'Username tidak boleh kosong.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed:
                        _isUpdatingProfile ? null : _updateProfile,
                        icon: _isUpdatingProfile
                            ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2))
                            : const Icon(Icons.save_outlined),
                        label: Text(_isUpdatingProfile
                            ? 'Menyimpan...'
                            : 'Simpan Perubahan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Change Password Card ───────────────
            _SectionCard(
              title: 'Ubah Kata Sandi',
              icon: Icons.lock_outline_rounded,
              child: Form(
                key: _passwordFormKey,
                child: Column(
                  children: [
                    _PasswordField(
                      controller: _currentPasswordCtrl,
                      label: 'Kata Sandi Saat Ini',
                      show: _showCurrentPassword,
                      onToggle: () => setState(
                              () => _showCurrentPassword = !_showCurrentPassword),
                      validator: (v) =>
                      (v == null || v.isEmpty)
                          ? 'Masukkan kata sandi saat ini.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _PasswordField(
                      controller: _newPasswordCtrl,
                      label: 'Kata Sandi Baru',
                      show: _showNewPassword,
                      onToggle: () => setState(
                              () => _showNewPassword = !_showNewPassword),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Masukkan kata sandi baru.';
                        }
                        if (v.length < 8) {
                          return 'Minimal 8 karakter.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _PasswordField(
                      controller: _confirmPasswordCtrl,
                      label: 'Konfirmasi Kata Sandi',
                      show: _showConfirmPassword,
                      onToggle: () => setState(() =>
                      _showConfirmPassword = !_showConfirmPassword),
                      validator: (v) =>
                      v != _newPasswordCtrl.text
                          ? 'Kata sandi tidak cocok.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isUpdatingPassword
                            ? null
                            : _changePassword,
                        icon: _isUpdatingPassword
                            ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2))
                            : const Icon(Icons.lock_reset_outlined),
                        label: Text(_isUpdatingPassword
                            ? 'Mengubah...'
                            : 'Ubah Kata Sandi'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Logout Button ──────────────────────
            OutlinedButton.icon(
              onPressed: _logout,
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
                side: BorderSide(color: colorScheme.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _avatarPlaceholder(ColorScheme colorScheme, String name) {
    return Container(
      color: colorScheme.primaryContainer,
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

// ── Reusable Section Card ────────────────────────
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}

// ── Reusable Password Field ──────────────────────
class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.show,
    required this.onToggle,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final bool show;
  final VoidCallback onToggle;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: !show,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(show ? Icons.visibility_off : Icons.visibility),
          onPressed: onToggle,
        ),
      ),
      validator: validator,
    );
  }
}