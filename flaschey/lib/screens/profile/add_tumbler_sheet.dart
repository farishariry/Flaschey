import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_exception.dart';
import '../../services/tumbler_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

void showAddTumblerSheet(BuildContext context, {VoidCallback? onAdded}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AddTumblerSheet(onAdded: onAdded),
  );
}

class _AddTumblerSheet extends StatefulWidget {
  final VoidCallback? onAdded;
  const _AddTumblerSheet({this.onAdded});

  @override
  State<_AddTumblerSheet> createState() => _AddTumblerSheetState();
}

class _AddTumblerSheetState extends State<_AddTumblerSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mlController = TextEditingController();
  bool _isSaving = false;

  // Preset tumbler options
  static const _presets = [
    {'name': 'Hydro Flask', 'ml': '500'},
    {'name': 'Stanley', 'ml': '1000'},
    {'name': 'Thermos', 'ml': '350'},
    {'name': 'YETI', 'ml': '600'},
    {'name': 'Nalgene', 'ml': '1000'},
    {'name': 'Contigo', 'ml': '470'},
  ];

  void _applyPreset(Map<String, String> preset) {
    _nameController.text = preset['name']!;
    _mlController.text = preset['ml']!;
    setState(() {});
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await TumblerService.instance.store(
        name: _nameController.text.trim(),
        capacityMl: int.parse(_mlController.text.trim()),
      );
      if (mounted) {
        Navigator.of(context).pop();
        widget.onAdded?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_nameController.text} added to your gallery'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is ApiException ? e.message : 'Gagal menambah tumbler'),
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
  void dispose() {
    _nameController.dispose();
    _mlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final botPad = MediaQuery.of(context).viewInsets.bottom +
        MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 0, 24, botPad + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            const SizedBox(height: 14),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Title
            Row(
              children: [
                Text('Add Tumbler',
                    style: AppTextStyles.h2.copyWith(color: Colors.white)),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close_rounded,
                        color: Colors.white.withOpacity(0.6), size: 18),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Quick presets
            Text(
              'QUICK SELECT',
              style: AppTextStyles.caption.copyWith(
                color: Colors.white.withOpacity(0.4),
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _presets
                    .map((p) => GestureDetector(
                          onTap: () => _applyPreset(
                              {'name': p['name']!, 'ml': p['ml']!}),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: _nameController.text == p['name']
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _nameController.text == p['name']
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.15),
                              ),
                            ),
                            child: Text(
                              p['name']!,
                              style: TextStyle(
                                color: _nameController.text == p['name']
                                    ? AppColors.primaryDark
                                    : Colors.white.withOpacity(0.7),
                                fontSize: 13,
                                fontWeight: _nameController.text == p['name']
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),

            const SizedBox(height: 24),

            // Name field
            _label('Tumbler Name'),
            const SizedBox(height: 8),
            _Field(
              controller: _nameController,
              hint: 'e.g. Hydro Flask',
              icon: Icons.local_drink_rounded,
              onChanged: (_) => setState(() {}),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),

            const SizedBox(height: 16),

            // Capacity field
            _label('Capacity (ml)'),
            const SizedBox(height: 8),
            _Field(
              controller: _mlController,
              hint: 'e.g. 500',
              icon: Icons.water_drop_rounded,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Capacity is required';
                final ml = int.tryParse(v);
                if (ml == null || ml < 50 || ml > 5000) {
                  return 'Enter a value between 50 and 5000';
                }
                return null;
              },
            ),

            const SizedBox(height: 28),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryDark,
                  disabledBackgroundColor: Colors.white.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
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
                        'Add to Gallery',
                        style: AppTextStyles.button
                            .copyWith(color: AppColors.primaryDark),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: AppTextStyles.labelMedium.copyWith(
        color: Colors.white.withOpacity(0.5),
        letterSpacing: 0.3,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  const _Field({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.25)),
        prefixIcon:
            Icon(icon, color: Colors.white.withOpacity(0.4), size: 20),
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
