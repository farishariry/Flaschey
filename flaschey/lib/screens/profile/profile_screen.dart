import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/profile.dart';
import '../../models/tumbler.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_config.dart';
import '../../services/api_exception.dart';
import '../../services/profile_service.dart';
import '../../services/tumbler_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import 'edit_profile_screen.dart';
import 'add_friends_sheet.dart';
import 'add_tumbler_sheet.dart';
import 'settings_screen.dart';
import 'connections_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileData? _profile;
  List<Tumbler> _tumblers = [];
  List<ProfileTrink> _myTrinks = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final username = context.read<AuthProvider>().currentUser?.username;
      if (username == null) {
        throw ApiException('Sesi tidak ditemukan. Silakan login ulang.');
      }
      final results = await Future.wait([
        ProfileService.instance.show(username),
        TumblerService.instance.index(),
        ProfileService.instance.myTrinks(),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as ProfileData;
        _tumblers = results[1] as List<Tumbler>;
        _myTrinks = (results[2] as ProfileTrinksPage).data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal memuat profil';
        _isLoading = false;
      });
    }
  }

  Future<void> _reloadTumblers() async {
    try {
      final tumblers = await TumblerService.instance.index();
      if (mounted) setState(() => _tumblers = tumblers);
    } catch (_) {}
  }

  ProfileTrink? get _todayTrink {
    final now = DateTime.now();
    for (final t in _myTrinks) {
      try {
        final posted = DateTime.parse(t.postedAt).toLocal();
        if (posted.year == now.year &&
            posted.month == now.month &&
            posted.day == now.day) {
          return t;
        }
      } catch (_) {}
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_error != null || _profile == null) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off_rounded,
                    color: Colors.white.withOpacity(0.3), size: 48),
                const SizedBox(height: 16),
                Text(
                  _error ?? 'Gagal memuat profil',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: Colors.white.withOpacity(0.6)),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _load,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profile = _profile!;
    final screenWidth = MediaQuery.of(context).size.width;
    final pfpHeight = screenWidth * (4 / 3) * 0.7;

    final avatarUrl = (profile.avatarUrl != null && profile.avatarUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${profile.avatarUrl}'
        : null;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── PFP full-width ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  // Background pfp
                  Container(
                    width: screenWidth,
                    height: pfpHeight,
                    color: AppColors.primaryDark,
                    child: avatarUrl != null
                        ? CachedNetworkImage(
                            imageUrl: avatarUrl,
                            width: screenWidth,
                            height: pfpHeight,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Center(
                              child: Icon(
                                Icons.person_rounded,
                                size: pfpHeight * 0.35,
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                            errorWidget: (_, __, ___) => Center(
                              child: Icon(
                                Icons.person_rounded,
                                size: pfpHeight * 0.35,
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                          )
                        : Center(
                            child: Icon(
                              Icons.person_rounded,
                              size: pfpHeight * 0.35,
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                  ),

                  // Gradient overlay bottom
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: pfpHeight * 0.5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.75),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),

                  // Top buttons: add friends (kiri) & settings (kanan)
                  Positioned(
                    top: topPad + 12,
                    left: 16,
                    child: _circleBtn(
                      icon: Icons.group_add_rounded,
                      onTap: () => showAddFriendsSheet(context),
                    ),
                  ),
                  Positioned(
                    top: topPad + 12,
                    right: 16,
                    child: _circleBtn(
                      icon: Icons.settings_rounded,
                      onTap: () => Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                            builder: (_) => const SettingsScreen()),
                      ),
                    ),
                  ),

                  // Streak badge (kiri bawah foto)
                  Positioned(
                    bottom: 80,
                    left: 20,
                    child: _streakBadge(profile.streakCount),
                  ),

                  // Name + username (bawah foto)
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '@${profile.username}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Info bawah pfp ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Friends / followers / following
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            await Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(
                                  builder: (_) => const ConnectionsScreen(initialTab: 0)),
                            );
                            if (mounted) _load();
                          },
                          child: _counterText('${profile.friendsCount}', 'friends'),
                        ),
                        _dot(),
                        GestureDetector(
                          onTap: () async {
                            await Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(
                                  builder: (_) => const ConnectionsScreen(initialTab: 1)),
                            );
                            if (mounted) _load();
                          },
                          child: _counterText('${profile.followersCount}', 'followers'),
                        ),
                        _dot(),
                        GestureDetector(
                          onTap: () async {
                            await Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(
                                  builder: (_) => const ConnectionsScreen(initialTab: 2)),
                            );
                            if (mounted) _load();
                          },
                          child: _counterText('${profile.followingCount}', 'following'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Share + Edit buttons
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 42,
                            child: OutlinedButton(
                              onPressed: () {
                                final link = 'flaschey.id/profile/${profile.username}';
                                Clipboard.setData(ClipboardData(text: link));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                        'Profile link copied to clipboard'),
                                    backgroundColor: AppColors.success,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                    color: Colors.white.withOpacity(0.2)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text('Share Profile',
                                  style: AppTextStyles.labelMedium
                                      .copyWith(color: Colors.white)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 42,
                          width: 42,
                          child: OutlinedButton(
                            onPressed: () async {
                              final result = await Navigator.of(context, rootNavigator: true)
                                  .push<bool>(
                                MaterialPageRoute(
                                  builder: (_) => EditProfileScreen(profile: profile),
                                ),
                              );
                              if (result == true && mounted) _load();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                  color: Colors.white.withOpacity(0.2)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: EdgeInsets.zero,
                            ),
                            child: const Icon(Icons.edit_rounded,
                                size: 18, color: Colors.white),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),

            // ── Today's Trink ────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _sectionDivider(),
            ),
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle("Today's Trink"),
                    const SizedBox(height: 12),
                    _TodayTrinkCard(trink: _todayTrink),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),

            // ── Tumbler Gallery ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _sectionDivider(),
            ),
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Tumbler Gallery'),
                    const SizedBox(height: 12),
                    _TumblerGallery(
                      tumblers: _tumblers,
                      onAdded: _reloadTumblers,
                    ),
                  ],
                ),
              ),
            ),

            // ── Pins ─────────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _sectionDivider(),
            ),
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _sectionTitle('Pins')),
                        Text(
                          'Shown on your profile',
                          style: AppTextStyles.caption.copyWith(
                              color: Colors.white.withOpacity(0.35)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Trinks pinned here are visible to your friends.',
                      style: AppTextStyles.caption
                          .copyWith(color: Colors.white.withOpacity(0.4)),
                    ),
                  ],
                ),
              ),
            ),
            if (profile.pinnedTrinks.isEmpty)
              SliverToBoxAdapter(
                child: Container(
                  color: AppColors.surface,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'No pinned trinks yet',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: Colors.white.withOpacity(0.35)),
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                    childAspectRatio: 1,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _PinCell(
                      trink: profile.pinnedTrinks[index],
                      index: index,
                    ),
                    childCount: profile.pinnedTrinks.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Widget _circleBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _streakBadge(int streak) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded,
              size: 16, color: AppColors.streakFire),
          const SizedBox(width: 5),
          Text(
            '$streak',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _counterText(String value, String label) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$value ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        '•',
        style: TextStyle(
            color: Colors.white.withOpacity(0.3), fontSize: 14),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: AppTextStyles.h4.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _sectionDivider() {
    return Container(
      height: 8,
      color: Colors.black.withOpacity(0.25),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TODAY'S TRINK CARD
// ─────────────────────────────────────────────────────────────────────────────

class _TodayTrinkCard extends StatelessWidget {
  final ProfileTrink? trink;
  const _TodayTrinkCard({required this.trink});

  @override
  Widget build(BuildContext context) {
    final t = trink;

    if (t == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.water_drop_outlined,
                size: 28, color: Colors.white.withOpacity(0.25)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'Belum ada trink hari ini',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: Colors.white.withOpacity(0.45)),
              ),
            ),
          ],
        ),
      );
    }

    String timeStr = '';
    try {
      final dt = DateTime.parse(t.postedAt).toLocal();
      timeStr =
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {}

    final photoUrl = (t.photoUrl != null && t.photoUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${t.photoUrl}'
        : null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          // Foto Trink kecil
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(18)),
            child: SizedBox(
              width: 110,
              height: 130,
              child: photoUrl != null
                  ? CachedNetworkImage(
                      imageUrl: photoUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: AppColors.primaryDark.withOpacity(0.5),
                        child: Center(
                          child: Icon(
                            Icons.camera_front_rounded,
                            size: 32,
                            color: Colors.white.withOpacity(0.15),
                          ),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: AppColors.primaryDark.withOpacity(0.5),
                        child: Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            size: 32,
                            color: Colors.white.withOpacity(0.15),
                          ),
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.primaryDark.withOpacity(0.5),
                      child: Center(
                        child: Icon(
                          Icons.camera_front_rounded,
                          size: 32,
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                    ),
            ),
          ),

          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded,
                          size: 12,
                          color: Colors.white.withOpacity(0.35)),
                      const SizedBox(width: 4),
                      Text(
                        timeStr,
                        style: AppTextStyles.caption.copyWith(
                            color: Colors.white.withOpacity(0.45)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.water_drop_rounded,
                          size: 12,
                          color: Colors.white.withOpacity(0.35)),
                      const SizedBox(width: 4),
                      Text(
                        '${t.mlAmount} ml',
                        style: AppTextStyles.caption.copyWith(
                            color: Colors.white.withOpacity(0.45)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(Icons.favorite_rounded,
                          size: 13,
                          color: Colors.white.withOpacity(0.35)),
                      const SizedBox(width: 4),
                      Text(
                        '${t.likesCount} likes',
                        style: AppTextStyles.caption.copyWith(
                            color: Colors.white.withOpacity(0.35)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TUMBLER GALLERY
// ─────────────────────────────────────────────────────────────────────────────

class _TumblerGallery extends StatelessWidget {
  final List<Tumbler> tumblers;
  final VoidCallback onAdded;
  const _TumblerGallery({required this.tumblers, required this.onAdded});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // Existing tumblers
          ...tumblers.map((t) => _TumblerCard(tumbler: t)),
          // Add card
          _AddTumblerCard(onAdded: onAdded),
        ],
      ),
    );
  }
}

class _TumblerCard extends StatelessWidget {
  final Tumbler tumbler;
  const _TumblerCard({required this.tumbler});

  @override
  Widget build(BuildContext context) {
    const color = AppColors.primary;
    return Container(
      width: 88,
      height: 110,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_drink_rounded,
              size: 26, color: color.withOpacity(0.85)),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              tumbler.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${tumbler.capacityMl} ml',
            style: TextStyle(
              color: Colors.white.withOpacity(0.45),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTumblerCard extends StatelessWidget {
  final VoidCallback onAdded;
  const _AddTumblerCard({required this.onAdded});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showAddTumblerSheet(context, onAdded: onAdded),
      child: Container(
        width: 88,
        height: 110,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.15),
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded,
                size: 26, color: Colors.white.withOpacity(0.3)),
            const SizedBox(height: 6),
            Text(
              'Add',
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PIN CELL
// ─────────────────────────────────────────────────────────────────────────────

class _PinCell extends StatelessWidget {
  final ProfileTrink trink;
  final int index;
  const _PinCell({required this.trink, required this.index});

  @override
  Widget build(BuildContext context) {
    final photoUrl = (trink.photoUrl != null && trink.photoUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${trink.photoUrl}'
        : null;

    String timeAgo = '';
    try {
      timeAgo = timeago.format(DateTime.parse(trink.postedAt).toLocal());
    } catch (_) {}

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Foto
          Container(
            color: AppColors.primaryDark.withOpacity(0.4 + (index % 3) * 0.1),
            child: photoUrl != null
                ? CachedNetworkImage(
                    imageUrl: photoUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Center(
                      child: Icon(
                        Icons.camera_front_rounded,
                        size: 24,
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 24,
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ),
                  )
                : Center(
                    child: Icon(
                      Icons.camera_front_rounded,
                      size: 24,
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
          ),

          // ML chip (kiri atas)
          Positioned(
            top: 6,
            left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                '${trink.mlAmount}ml',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // Pin icon (kanan atas)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.45),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Icon(Icons.push_pin_rounded,
                  size: 10, color: Colors.white.withOpacity(0.7)),
            ),
          ),

          // Time ago (kanan bawah)
          if (timeAgo.isNotEmpty)
            Positioned(
              bottom: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.45),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  timeAgo,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
