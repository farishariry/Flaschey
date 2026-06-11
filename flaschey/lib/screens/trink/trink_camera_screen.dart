import 'dart:math' as math;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/api_exception.dart';
import '../../services/trink_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../routes/app_router.dart';

class TrinkCameraScreen extends StatefulWidget {
  const TrinkCameraScreen({super.key});

  @override
  State<TrinkCameraScreen> createState() => _TrinkCameraScreenState();
}

class _TrinkCameraScreenState extends State<TrinkCameraScreen> {
  int _selectedMl = 250;
  bool _captured = false;
  bool _isPosting = false;
  Uint8List? _photoBytes;
  String? _photoFilename;

  CameraController? _cameraController;
  bool _isCameraReady = false;
  String? _cameraError;

  final List<int> _mlOptions = [100, 150, 200, 250, 300, 350, 400, 500, 600, 750, 1000];

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    setState(() => _cameraError = null);
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _cameraError = 'Kamera tidak ditemukan');
        return;
      }
      // Prefer front camera (selfie-style), fallback to the laptop's webcam.
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.low,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _isCameraReady = true;
      });
    } catch (e) {
      debugPrint('Camera init error: $e');
      if (mounted) {
        setState(() => _cameraError = _describeCameraError(e));
      }
    }
  }

  String _describeCameraError(Object e) {
    if (e is CameraException) {
      return 'Tidak bisa mengakses kamera (${e.code}).\n${e.description ?? ''}';
    }
    return 'Tidak bisa mengakses kamera.\n$e';
  }

  Future<void> _onCapture() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _photoFilename = file.name;
        _captured = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Gagal mengambil foto'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void _onRetake() => setState(() {
        _captured = false;
        _photoBytes = null;
        _photoFilename = null;
      });

  Future<void> _onPost() async {
    setState(() => _isPosting = true);
    try {
      await TrinkService.instance.store(
        mlAmount: _selectedMl,
        photoBytes: _photoBytes,
        photoFilename: _photoFilename,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Trink posted! +$_selectedMl ml'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        context.go(AppRoutes.home);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is ApiException ? e.message : 'Gagal posting trink'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _captured ? _buildPreview(context) : _buildCamera(context),
    );
  }

  // ── CAMERA VIEW ─────────────────────────────────────────────────────────────

  Widget _buildCamera(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topPad = MediaQuery.of(context).padding.top;
    final botPad = MediaQuery.of(context).padding.bottom;
    final viewfinderWidth = size.width - 48;
    final viewfinderHeight = viewfinderWidth * (4 / 3);

    return Stack(
      children: [
        // Viewfinder 3:4
        Positioned(
          top: topPad + 60,
          left: 24,
          right: 24,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: viewfinderHeight,
              width: viewfinderWidth,
              color: AppColors.primaryDark,
              child: _buildCameraPreview(),
            ),
          ),
        ),

        // App bar
        Positioned(
          top: topPad,
          left: 0,
          right: 0,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded,
                      color: Colors.white, size: 20),
                  onPressed: () => context.go(AppRoutes.home),
                ),
                const Spacer(),
                Image.asset('assets/images/icon-light.png', height: 28),
                const Spacer(),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),

        // Bottom controls
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(24, 20, 24, botPad + 24),
            color: AppColors.background,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'How much did you drink?',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: Colors.white.withOpacity(0.6)),
                ),
                const SizedBox(height: 12),

                // ML chips
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _mlOptions.length,
                    itemBuilder: (context, i) {
                      final ml = _mlOptions[i];
                      final selected = _selectedMl == ml;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedMl = ml),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white
                                : Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: selected
                                ? null
                                : Border.all(
                                    color: Colors.white.withOpacity(0.2)),
                          ),
                          child: Text(
                            '${ml}ml',
                            style: TextStyle(
                              color: selected
                                  ? AppColors.primaryDark
                                  : Colors.white.withOpacity(0.7),
                              fontSize: 13,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                // Shutter
                _ShutterButton(onTap: _isCameraReady ? _onCapture : null),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── LIVE CAMERA PREVIEW (laptop webcam via getUserMedia on web) ─────────────

  Widget _buildCameraPreview() {
    if (_cameraError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.videocam_off_rounded,
                  size: 48, color: Colors.white.withOpacity(0.3)),
              const SizedBox(height: 12),
              Text(
                _cameraError!,
                textAlign: TextAlign.center,
                style: AppTextStyles.labelMedium
                    .copyWith(color: Colors.white.withOpacity(0.6)),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _initCamera,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final controller = _cameraController;
    if (!_isCameraReady || controller == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final isFront = controller.description.lensDirection == CameraLensDirection.front;
    final preview = CameraPreview(controller);

    // CameraPreview reports size in landscape terms; swap width/height so it
    // covers a portrait viewfinder without distortion.
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: controller.value.previewSize?.height ?? 1,
          height: controller.value.previewSize?.width ?? 1,
          child: isFront
              ? Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationY(math.pi),
                  child: preview,
                )
              : preview,
        ),
      ),
    );
  }

  // ── PREVIEW VIEW ────────────────────────────────────────────────────────────

  Widget _buildPreview(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topPad = MediaQuery.of(context).padding.top;
    final botPad = MediaQuery.of(context).padding.bottom;

    final cardWidth = size.width - 64;
    final cardHeight = cardWidth * (4 / 3);

    final now = TimeOfDay.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return Stack(
      children: [
        // Scrollable content
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(32, topPad + 72, 32, botPad + 120),
          child: Column(
            children: [
              // Photo card 3:4
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: cardWidth,
                  height: cardHeight,
                  color: AppColors.primaryDark,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_photoBytes != null)
                        Image.memory(_photoBytes!, fit: BoxFit.cover)
                      else
                        Center(
                          child: Icon(
                            Icons.camera_front_rounded,
                            size: 64,
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                      // Gradient overlay bottom
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: cardHeight * 0.3,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.6),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                      // ML chip
                      Positioned(
                        left: 12,
                        bottom: 12,
                        child: _overlayChip(
                            Icons.water_drop_rounded, '$_selectedMl ml'),
                      ),
                      // Time chip
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: _overlayChip(
                            Icons.access_time_rounded, timeStr),
                      ),
                      // Streak badge — top right inside card
                      Positioned(
                        top: 12,
                        right: 12,
                        child: _StreakBadge(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // App bar
        Positioned(
          top: topPad,
          left: 0,
          right: 0,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded,
                      color: Colors.white, size: 20),
                  onPressed: _onRetake,
                ),
                const Spacer(),
                Image.asset('assets/images/icon-light.png', height: 28),
                const Spacer(),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),

        // SEND button — BeReal style fixed bottom
        Positioned(
          bottom: botPad + 24,
          left: 0,
          right: 0,
          child: Center(
            child: GestureDetector(
              onTap: _isPosting ? null : _onPost,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                    horizontal: 40, vertical: 16),
                decoration: BoxDecoration(
                  color: _isPosting
                      ? Colors.white.withOpacity(0.3)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: _isPosting
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.primaryDark,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'SEND',
                            style: TextStyle(
                              color: AppColors.primaryDark,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded,
                              color: AppColors.primaryDark, size: 20),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _overlayChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white.withOpacity(0.85)),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STREAK BADGE — animasi menyala kalau streak baru dimulai (streak == 1)
// ─────────────────────────────────────────────────────────────────────────────

class _StreakBadge extends StatefulWidget {
  @override
  State<_StreakBadge> createState() => _StreakBadgeState();
}

class _StreakBadgeState extends State<_StreakBadge>
    with SingleTickerProviderStateMixin {
  static const int _streak = 8; // TODO: ganti dari data user
  static const bool _isNewStreak = false; // true kalau streak baru dimulai

  late final AnimationController _ctrl;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _glow = Tween(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    if (_isNewStreak) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(20),
        border: _isNewStreak
            ? Border.all(color: AppColors.streakFire, width: 1.5)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded,
              size: 14, color: AppColors.streakFire),
          const SizedBox(width: 5),
          Text(
            _isNewStreak ? 'New streak!' : '$_streak streak',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (!_isNewStreak) return badge;

    return AnimatedBuilder(
      animation: _glow,
      builder: (_, child) => Opacity(opacity: _glow.value, child: child),
      child: badge,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHUTTER BUTTON
// ─────────────────────────────────────────────────────────────────────────────

class _ShutterButton extends StatefulWidget {
  final VoidCallback? onTap;
  const _ShutterButton({required this.onTap});

  @override
  State<_ShutterButton> createState() => _ShutterButtonState();
}

class _ShutterButtonState extends State<_ShutterButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _ctrl.forward();
  void _onTapUp(_) async {
    await _ctrl.reverse();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      onTapDown: enabled ? _onTapDown : null,
      onTapUp: enabled ? _onTapUp : null,
      onTapCancel: enabled ? () => _ctrl.reverse() : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
