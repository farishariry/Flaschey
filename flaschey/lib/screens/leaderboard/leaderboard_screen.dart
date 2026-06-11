import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/trink.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_config.dart';
import '../../services/api_exception.dart';
import '../../services/trink_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<LeaderboardEntry> _daily = [];
  List<LeaderboardEntry> _weekly = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        TrinkService.instance.leaderboardDaily(),
        TrinkService.instance.leaderboardWeekly(),
      ]);
      if (!mounted) return;
      setState(() {
        _daily = results[0];
        _weekly = results[1];
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal memuat leaderboard';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final myId = context.watch<AuthProvider>().currentUser?.id;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────
          SizedBox(height: topPad + 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(
              children: [
                Icon(Icons.leaderboard_rounded,
                    color: Colors.white, size: 24),
                const SizedBox(width: 10),
                Text(
                  'Leaderboard',
                  style: AppTextStyles.h2.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Who drinks the most today?',
                style: AppTextStyles.bodySmall
                    .copyWith(color: Colors.white.withOpacity(0.5)),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ── Tab bar ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Today'),
                  Tab(text: 'This Week'),
                ],
                labelStyle: AppTextStyles.labelMedium,
                labelColor: AppColors.primaryDark,
                unselectedLabelColor: Colors.white.withOpacity(0.5),
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                padding: const EdgeInsets.all(4),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ── Content ───────────────────────────────────────────────
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _error != null
                    ? _buildError()
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildContent(_daily, myId),
                          _buildContent(_weekly, myId),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 80, 24, 100),
        children: [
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
              onPressed: _load,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Coba lagi'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<LeaderboardEntry> board, int? myId) {
    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: board.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 80, 20, 100),
              children: [
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.leaderboard_outlined,
                          size: 48, color: Colors.white.withOpacity(0.15)),
                      const SizedBox(height: 12),
                      Text('No data yet',
                          style: AppTextStyles.labelLarge
                              .copyWith(color: Colors.white.withOpacity(0.35))),
                    ],
                  ),
                ),
              ],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              children: [
                if (board.length >= 3) ...[
                  _buildPodium(board.take(3).toList()),
                  const SizedBox(height: 20),
                  ...board.skip(3).map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildTile(e, myId),
                      )),
                ] else
                  ...board.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildTile(e, myId),
                      )),
              ],
            ),
    );
  }

  Widget _buildPodium(List<LeaderboardEntry> top3) {
    // Layout: #2 kiri, #1 tengah (lebih tinggi), #3 kanan
    final order = [top3[1], top3[0], top3[2]]; // 2 1 3
    final heights = [88.0, 110.0, 72.0]; // tinggi avatar area

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) {
        final entry = order[i];
        final rank = entry.rank;
        final isCenter = i == 1;
        final rankColors = {
          1: AppColors.gold,
          2: AppColors.silver,
          3: AppColors.bronze,
        };
        final color = rankColors[rank]!;
        final avatarR = isCenter ? 32.0 : 24.0;

        final rankIcons = {
          1: Icons.emoji_events_rounded,
          2: Icons.military_tech_rounded,
          3: Icons.workspace_premium_rounded,
        };

        final avatarUrl = (entry.avatarUrl != null && entry.avatarUrl!.isNotEmpty)
            ? '${ApiConfig.storageBaseUrl}${entry.avatarUrl}'
            : null;

        return Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Medal icon
              Icon(rankIcons[rank], color: color, size: isCenter ? 28 : 22),
              const SizedBox(height: 6),

              // Avatar
              CircleAvatar(
                radius: avatarR,
                backgroundColor: color.withOpacity(0.2),
                backgroundImage: avatarUrl != null
                    ? CachedNetworkImageProvider(avatarUrl)
                    : null,
                child: avatarUrl == null
                    ? Text(
                        entry.initial,
                        style: TextStyle(
                          color: color,
                          fontSize: isCenter ? 22 : 16,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: 8),

              // Name
              Text(
                entry.name,
                style: AppTextStyles.labelMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),

              // ML
              Text(
                '${_formatMl(entry.totalMl)} ml',
                style: AppTextStyles.caption.copyWith(
                  color: color.withOpacity(0.85),
                ),
              ),
              const SizedBox(height: 10),

              // Podium block
              Container(
                height: heights[i],
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                  border: Border.all(color: color.withOpacity(0.25)),
                ),
                child: Center(
                  child: Text(
                    '#$rank',
                    style: TextStyle(
                      color: color,
                      fontSize: isCenter ? 20 : 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTile(LeaderboardEntry entry, int? myId) {
    final isMe = entry.userId == myId;
    final avatarUrl = (entry.avatarUrl != null && entry.avatarUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${entry.avatarUrl}'
        : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isMe
            ? Colors.white.withOpacity(0.12)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: isMe
            ? Border.all(color: Colors.white.withOpacity(0.3))
            : Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(
            width: 32,
            child: Text(
              '#${entry.rank}',
              style: AppTextStyles.labelLarge.copyWith(
                color: Colors.white.withOpacity(0.4),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          // Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withOpacity(0.1),
            backgroundImage: avatarUrl != null
                ? CachedNetworkImageProvider(avatarUrl)
                : null,
            child: avatarUrl == null
                ? Text(
                    entry.initial,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),

          const SizedBox(width: 12),

          // Name + username
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      entry.name,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.25)),
                        ),
                        child: Text(
                          'You',
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  '@${entry.username}',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withOpacity(0.35),
                  ),
                ),
              ],
            ),
          ),

          // Streak
          if (entry.streakCount > 0) ...[
            Icon(Icons.local_fire_department_rounded,
                size: 14, color: AppColors.streakFire),
            const SizedBox(width: 3),
            Text(
              '${entry.streakCount}',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.streakFire,
              ),
            ),
            const SizedBox(width: 12),
          ],

          // ML
          Text(
            '${_formatMl(entry.totalMl)} ml',
            style: AppTextStyles.labelMedium.copyWith(
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  String _formatMl(int ml) {
    if (ml >= 1000) {
      final k = ml / 1000;
      return k == k.truncateToDouble() ? '${k.toInt()}k' : '${k.toStringAsFixed(1)}k';
    }
    return '$ml';
  }
}
