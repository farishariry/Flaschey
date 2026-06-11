import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/profile.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_config.dart';
import '../../services/api_exception.dart';
import '../../services/profile_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class EditProfileScreen extends StatefulWidget {
  final ProfileData profile;

  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nicknameController;
  late final TextEditingController _usernameController;
  bool _isSaving = false;
  Uint8List? _avatarBytes;
  String? _avatarFilename;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(text: widget.profile.name);
    _usernameController = TextEditingController(text: widget.profile.username);
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      setState(() {
        _avatarBytes = bytes;
        _avatarFilename = image.name;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Gagal membuka galeri'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      if (_avatarBytes != null) {
        await ProfileService.instance.updateAvatar(
          _avatarBytes!,
          filename: _avatarFilename,
        );
      }

      final name = _nicknameController.text.trim();
      final username = _usernameController.text.trim();
      await ProfileService.instance.update(
        name: name != widget.profile.name ? name : null,
        username: username != widget.profile.username ? username : null,
      );

      if (mounted) {
        await context.read<AuthProvider>().refreshMe();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile updated'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is ApiException ? e.message : 'Gagal menyimpan perubahan'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    final avatarUrl = (widget.profile.avatarUrl != null && widget.profile.avatarUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${widget.profile.avatarUrl}'
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── App bar ───────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(8, topPad + 8, 16, 0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded,
                      color: Colors.white, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Text(
                    'Edit Profile',
                    style: AppTextStyles.h3.copyWith(color: Colors.white),
                  ),
                ),
                // Save button
                _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : GestureDetector(
                        onTap: _save,
                        child: Text(
                          'Save',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ],
            ),
          ),

          // ── Content ───────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PFP picker
                    Center(
                      child: GestureDetector(
                        onTap: _pickAvatar,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 48,
                              backgroundColor: AppColors.primaryDark,
                              backgroundImage: _avatarBytes != null
                                  ? MemoryImage(_avatarBytes!) as ImageProvider
                                  : (avatarUrl != null
                                      ? CachedNetworkImageProvider(avatarUrl) as ImageProvider
                                      : null),
                              child: _avatarBytes == null && avatarUrl == null
                                  ? Text(
                                      widget.profile.initial,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 36,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    )
                                  : null,
                            ),
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppColors.background, width: 2),
                                ),
                                child: Icon(
                                  Icons.camera_alt_rounded,
                                  size: 14,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    Center(
                      child: GestureDetector(
                        onTap: _pickAvatar,
                        child: Text(
                          'Change photo',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: Colors.white.withOpacity(0.5),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 36),

                    // ── Nickname ───────────────────────────────────
                    _FieldLabel('Nickname'),
                    const SizedBox(height: 8),
                    _Field(
                      controller: _nicknameController,
                      hint: 'Your display name',
                      prefixIcon: Icons.badge_rounded,
                      maxLength: 30,
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Nickname is required';
                        }
                        if (v.trim().length < 2) {
                          return 'At least 2 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'This is how your name appears on your profile and posts.',
                      style: AppTextStyles.caption.copyWith(
                          color: Colors.white.withOpacity(0.35)),
                    ),

                    const SizedBox(height: 24),

                    // ── Username ───────────────────────────────────
                    _FieldLabel('Username'),
                    const SizedBox(height: 8),
                    _Field(
                      controller: _usernameController,
                      hint: 'yourhandle',
                      prefixIcon: Icons.alternate_email_rounded,
                      maxLength: 20,
                      prefixText: '@',
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Username is required';
                        }
                        if (v.trim().length < 3) {
                          return 'At least 3 characters';
                        }
                        final valid = RegExp(r'^[a-zA-Z0-9._]+$');
                        if (!valid.hasMatch(v.trim())) {
                          return 'Only letters, numbers, . and _ allowed';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your unique handle. Only letters, numbers, . and _ are allowed.',
                      style: AppTextStyles.caption.copyWith(
                          color: Colors.white.withOpacity(0.35)),
                    ),

                    const SizedBox(height: 40),

                    // Save button (bottom)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                          disabledBackgroundColor:
                              Colors.white.withOpacity(0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: _isSaving
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primaryDark,
                                ),
                              )
                            : Text(
                                'Save Changes',
                                style: AppTextStyles.button.copyWith(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.labelMedium.copyWith(
        color: Colors.white.withOpacity(0.55),
        letterSpacing: 0.3,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final int maxLength;
  final String? prefixText;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  const _Field({
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    required this.maxLength,
    this.prefixText,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
      maxLength: maxLength,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.25)),
        prefixIcon: Icon(prefixIcon,
            color: Colors.white.withOpacity(0.4), size: 20),
        prefixText: prefixText,
        prefixStyle: TextStyle(
          color: Colors.white.withOpacity(0.5),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        counterStyle: TextStyle(color: Colors.white.withOpacity(0.25)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.error.withOpacity(0.7)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.error.withOpacity(0.7)),
        ),
        errorStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
