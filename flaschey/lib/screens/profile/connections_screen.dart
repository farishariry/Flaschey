import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_config.dart';
import '../../services/api_exception.dart';
import '../../services/friendship_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

// ── Screen ────────────────────────────────────────────────────────────────────

class ConnectionsScreen extends StatefulWidget {
  final int initialTab; // 0 = friends, 1 = followers, 2 = following

  const ConnectionsScreen({super.key, this.initialTab = 0});

  @override
  State<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends State<ConnectionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  List<UserCard> _friends = [];
  List<UserCard> _followers = [];
  List<UserCard> _following = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tab = TabController(
        length: 3, vsync: this, initialIndex: widget.initialTab);
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        FriendshipService.instance.friends(),
        FriendshipService.instance.followers(),
        FriendshipService.instance.following(),
      ]);
      if (!mounted) return;
      setState(() {
        _friends = results[0];
        _followers = results[1];
        _following = results[2];
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal memuat koneksi';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final name = context.watch<AuthProvider>().currentUser?.name ?? '';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // ── App bar ─────────────────────────────────────────────────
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
                    name,
                    style: AppTextStyles.h3.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          if (_isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (_error != null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off_rounded,
                        color: Colors.white.withOpacity(0.3), size: 48),
                    const SizedBox(height: 16),
                    Text(
                      _error!,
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
            )
          else ...[
            // ── Tab bar ──────────────────────────────────────────────────
            TabBar(
              controller: _tab,
              tabs: [
                Tab(text: '${_friends.length} friends'),
                Tab(text: '${_followers.length} followers'),
                Tab(text: '${_following.length} following'),
              ],
              labelStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withOpacity(0.35),
              indicatorColor: Colors.white,
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorWeight: 2,
              dividerColor: Colors.white.withOpacity(0.08),
            ),

            // ── Tab content ──────────────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  _UserList(
                    users: _friends,
                    emptyLabel: 'No friends yet',
                    onRefresh: _load,
                  ),
                  _UserList(
                    users: _followers,
                    emptyLabel: 'No followers yet',
                    onRefresh: _load,
                  ),
                  _UserList(
                    users: _following,
                    emptyLabel: 'Not following anyone',
                    onRefresh: _load,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── User list tab ─────────────────────────────────────────────────────────────

class _UserList extends StatelessWidget {
  final List<UserCard> users;
  final String emptyLabel;
  final Future<void> Function() onRefresh;

  const _UserList({
    required this.users,
    required this.onRefresh,
    this.emptyLabel = 'Nothing here yet',
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: users.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [_buildEmpty()],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              children: users.map((u) => _UserTile(user: u)).toList(),
            ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.only(top: 100),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline_rounded,
                size: 48, color: Colors.white.withOpacity(0.15)),
            const SizedBox(height: 12),
            Text(emptyLabel,
                style: AppTextStyles.labelLarge
                    .copyWith(color: Colors.white.withOpacity(0.35))),
          ],
        ),
      ),
    );
  }
}

// ── User tile ─────────────────────────────────────────────────────────────────

class _UserTile extends StatefulWidget {
  final UserCard user;

  const _UserTile({required this.user});

  @override
  State<_UserTile> createState() => _UserTileState();
}

class _UserTileState extends State<_UserTile> {
  late String _friendship;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _friendship = widget.user.friendship ?? 'none';
  }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e is ApiException ? e.message : 'Gagal, coba lagi'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _onAdd() async {
    setState(() => _isBusy = true);
    try {
      final status = await FriendshipService.instance.sendRequest(widget.user.id);
      if (mounted) setState(() => _friendship = status);
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _onAccept() async {
    setState(() => _isBusy = true);
    try {
      final status = await FriendshipService.instance.accept(widget.user.id);
      if (mounted) setState(() => _friendship = status);
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _onRemove() async {
    setState(() => _isBusy = true);
    try {
      await FriendshipService.instance.remove(widget.user.id);
      if (mounted) setState(() => _friendship = 'none');
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final avatarUrl = (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${user.avatarUrl}'
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          // Avatar + streak badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primaryDark,
                backgroundImage: avatarUrl != null
                    ? CachedNetworkImageProvider(avatarUrl)
                    : null,
                child: avatarUrl == null
                    ? Text(
                        user.initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : null,
              ),
              if (user.streakCount > 0)
                Positioned(
                  bottom: -4,
                  left: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.local_fire_department_rounded,
                            size: 11, color: AppColors.streakFire),
                        const SizedBox(width: 2),
                        Text(
                          '${user.streakCount}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 14),

          // Name + username
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '@${user.username}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // Action button
          _buildActionButton(),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    if (_isBusy) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    }

    switch (_friendship) {
      case 'friends':
        return _pillButton(
          label: 'Friend',
          filled: false,
          onTap: _onRemove,
        );
      case 'request_sent':
        return _pillButton(
          label: 'Pending',
          filled: false,
          onTap: null,
        );
      case 'request_received':
        return _pillButton(
          label: 'Accept',
          filled: true,
          onTap: _onAccept,
        );
      default:
        return _pillButton(
          label: 'Add',
          filled: true,
          onTap: _onAdd,
        );
    }
  }

  Widget _pillButton({
    required String label,
    required bool filled,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          color: filled ? Colors.white : Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(24),
          border: filled
              ? null
              : Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: filled ? AppColors.primaryDark : Colors.white.withOpacity(0.5),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
