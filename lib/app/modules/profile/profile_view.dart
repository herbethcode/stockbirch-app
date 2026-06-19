import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../data/providers/api_provider.dart';
import '../../data/services/auth_service.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';

/// The signed-in user's own profile: edit name/phone and change password.
class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _auth = Get.find<AuthService>();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  final _password = TextEditingController();
  bool _saving = false;
  String? _pickedImagePath;

  @override
  void initState() {
    super.initState();
    final u = _auth.currentUser.value;
    _name = TextEditingController(text: u?.fullName ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() => _pickedImagePath = picked.path);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await _auth.updateProfile(
        {
          'full_name': _name.text.trim(),
          'phone': _phone.text.trim(),
          if (_password.text.isNotEmpty) 'password': _password.text,
        },
        imagePath: _pickedImagePath,
      );
      _password.clear();
      setState(() => _pickedImagePath = null);
      Snack.success('Profile updated.'.tr);
    } on ApiException catch (e) {
      Snack.error(e.message);
    } catch (_) {
      Snack.error('Could not update profile.'.tr);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.profile,
      title: 'Profile'.tr,
      showBack: true,
      showBottomNav: false,
      body: Obx(() {
        final u = _auth.currentUser.value;
        if (u == null) return const SizedBox.shrink();
        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Column(
                  children: [
                    _AvatarPicker(
                      imagePath: _pickedImagePath,
                      avatarUrl: AppConfig.mediaUrl(u.avatar),
                      initial: (u.fullName.isNotEmpty ? u.fullName : u.email)[0]
                          .toUpperCase(),
                      onTap: _saving ? null : _pickImage,
                    ),
                    const SizedBox(height: 12),
                    Text(u.email,
                        style: Theme.of(context).textTheme.bodyMedium),
                    if (u.roleDisplay.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Chip(
                          label: Text(u.roleDisplay),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: 'Full name'.tr),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: 'Phone'.tr),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'New password (leave blank to keep)'.tr,
                ),
                validator: (v) => (v != null && v.isNotEmpty && v.length < 8)
                    ? 'Min 8 characters.'.tr
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colors.white))
                    : Text('Save changes'.tr),
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Circular avatar that previews a newly-picked image, otherwise the saved
/// network avatar, otherwise the user's initial — with a camera badge to edit.
class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({
    required this.imagePath,
    required this.avatarUrl,
    required this.initial,
    required this.onTap,
  });

  final String? imagePath;
  final String avatarUrl;
  final String initial;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    ImageProvider? image;
    if (imagePath != null && imagePath!.isNotEmpty) {
      image = FileImage(File(imagePath!));
    } else if (avatarUrl.isNotEmpty) {
      image = NetworkImage(avatarUrl);
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            backgroundImage: image,
            child: image == null
                ? Text(
                    initial,
                    style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary),
                  )
                : null,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: theme.cardColor, width: 2),
              ),
              child: const Icon(Icons.camera_alt,
                  size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
