import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/trink.dart';
import '../../services/api_exception.dart';
import '../../services/trink_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../routes/app_router.dart';
import 'widgets/bereal_post_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  double _headerOpacity = 1.0;

  List<Trink> _posts = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFeed();
  }

  Future<void> _loadFeed() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final page = await TrinkService.instance.feed();
      if (!mounted) return;
      setState(() {
        _posts = page.data;
        _currentPage = page.currentPage;
        _lastPage = page.lastPage;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal memuat feed';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _currentPage >= _lastPage) return;

    setState(() => _isLoadingMore = true);
    try {
      final page = await TrinkService.instance.feed(page: _currentPage + 1);
      if (!mounted) return;
      setState(() {
        _posts = [..._posts, ...page.data];
        _currentPage = page.currentPage;
        _lastPage = page.lastPage;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    // Header mulai fade di scroll 0–60px
    final opacity = (1.0 - (offset / 60.0)).clamp(0.0, 1.0);
    if ((opacity - _headerOpacity).abs() > 0.01) {
      setState(() => _headerOpacity = opacity);
    }

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // ── Feed ──────────────────────────────────────────────────────
          RefreshIndicator(
            onRefresh: _loadFeed,
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            child: _buildBody(topPad),
          ),

          // ── Header (fades on scroll) ───────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              opacity: _headerOpacity,
              duration: const Duration(milliseconds: 50),
              child: Container(
                padding: EdgeInsets.fromLTRB(20, topPad + 12, 20, 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.background,
                      AppColors.background.withOpacity(0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.6, 1.0],
                  ),
                ),
                child: Row(
                  children: [
                    // Kiri: placeholder selebar tombol kanan agar logo benar-benar di tengah
                    const SizedBox(width: 84), // 38 + 8 + 38

                    const Spacer(),

                    // Logo di tengah
                    Image.asset(
                      'assets/images/logo-light.png',
                      height: 36,
                    ),

                    const Spacer(),

                    // Kanan: DM + Notif
                    _headerIconBtn(
                      icon: Icons.send_rounded,
                      onTap: () => context.go(AppRoutes.inbox),
                    ),
                    const SizedBox(width: 8),
                    _headerIconBtn(
                      icon: Icons.notifications_outlined,
                      onTap: () => context.go(AppRoutes.notifications),
                      hasBadge: true,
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

  Widget _buildBody(double topPad) {
    if (_isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(0, topPad + 72, 0, 100),
        children: const [
          SizedBox(height: 160),
          Center(child: CircularProgressIndicator(color: AppColors.primary)),
        ],
      );
    }

    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(24, topPad + 72, 24, 100),
        children: [
          const SizedBox(height: 80),
          Icon(Icons.cloud_off_rounded, color: Colors.white.withOpacity(0.3), size: 48),
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withOpacity(0.6)),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: _loadFeed,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Coba lagi'),
            ),
          ),
        ],
      );
    }

    if (_posts.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(24, topPad + 72, 24, 100),
        children: [
          const SizedBox(height: 100),
          Icon(Icons.water_drop_outlined, color: Colors.white.withOpacity(0.2), size: 56),
          const SizedBox(height: 16),
          Text(
            'Belum ada trink hari ini.\nJadi yang pertama!',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withOpacity(0.5)),
          ),
        ],
      );
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(0, topPad + 72, 0, 100),
      itemCount: _posts.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _posts.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        return BerealPostCard(
          key: ValueKey(_posts[index].id),
          trink: _posts[index],
        );
      },
    );
  }

  Widget _headerIconBtn({
    required IconData icon,
    required VoidCallback onTap,
    bool hasBadge = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Stack(
          children: [
            Center(
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            if (hasBadge)
              Positioned(
                right: 7,
                top: 7,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
