import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../services/api_config.dart';
import '../../services/api_exception.dart';
import '../../services/friendship_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

// ── Entry point ───────────────────────────────────────────────────────────────

void showAddFriendsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AddFriendsSheet(),
  );
}

// ── Sheet ─────────────────────────────────────────────────────────────────────

class _AddFriendsSheet extends StatefulWidget {
  const _AddFriendsSheet();

  @override
  State<_AddFriendsSheet> createState() => _AddFriendsSheetState();
}

class _AddFriendsSheetState extends State<_AddFriendsSheet> {
  final _searchController = TextEditingController();
  String _query = '';
  Timer? _debounce;

  List<UserCard> _users = [];
  bool _isLoading = true;
  String? _error;

  // Track which users have been added or dismissed
  final Set<int> _added = {};
  final Set<int> _dismissed = {};

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadSuggestions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final users = await FriendshipService.instance.suggestions();
      if (!mounted) return;
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal memuat saran';
        _isLoading = false;
      });
    }
  }

  Future<void> _search(String query) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final users = await FriendshipService.instance.search(query);
      if (!mounted) return;
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal mencari';
        _isLoading = false;
      });
    }
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final q = value.trim();
      if (q.isEmpty) {
        _loadSuggestions();
      } else {
        _search(q);
      }
    });
  }

  Future<void> _onAdd(UserCard user) async {
    try {
      await FriendshipService.instance.sendRequest(user.id);
      if (mounted) setState(() => _added.add(user.id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : 'Gagal mengirim permintaan'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  List<UserCard> get _filtered =>
      _users.where((u) => !_dismissed.contains(u.id)).toList();

  @override
  Widget build(BuildContext context) {
    final botPad = MediaQuery.of(context).padding.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.93,
      minChildSize: 0.6,
      maxChildSize: 0.93,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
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
              const SizedBox(height: 20),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Text(
                      'Add Friends',
                      style: AppTextStyles.h2.copyWith(color: Colors.white),
                    ),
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
              ),

              const SizedBox(height: 20),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TextField(
                  controller: _searchController,
                  style: AppTextStyles.bodyLarge.copyWith(color: Colors.white),
                  onChanged: _onQueryChanged,
                  decoration: InputDecoration(
                    hintText: 'Search by username...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    prefixIcon: Icon(Icons.search_rounded,
                        color: Colors.white.withOpacity(0.4), size: 22),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close_rounded,
                                color: Colors.white.withOpacity(0.4), size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _onQueryChanged('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Section label
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _query.isEmpty ? 'RECOMMENDED FRIENDS' : 'RESULTS',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: Colors.white.withOpacity(0.4),
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // List
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      )
                    : _error != null
                        ? Center(
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyMedium
                                  .copyWith(color: Colors.white.withOpacity(0.6)),
                            ),
                          )
                        : _filtered.isEmpty
                            ? _buildEmpty()
                            : ListView.builder(
                                controller: scrollController,
                                padding: EdgeInsets.fromLTRB(
                                    24, 0, 24, botPad + 24),
                                itemCount: _filtered.length,
                                itemBuilder: (context, i) => _FriendTile(
                                  user: _filtered[i],
                                  isAdded: _added.contains(_filtered[i].id) ||
                                      _filtered[i].friendship == 'request_sent' ||
                                      _filtered[i].friendship == 'friends',
                                  onAdd: () => _onAdd(_filtered[i]),
                                  onDismiss: () => setState(() {
                                    _dismissed.add(_filtered[i].id);
                                  }),
                                ),
                              ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_rounded,
              size: 44, color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 12),
          Text('No users found',
              style: AppTextStyles.labelLarge
                  .copyWith(color: Colors.white.withOpacity(0.4))),
        ],
      ),
    );
  }
}

// ── Friend tile ───────────────────────────────────────────────────────────────

class _FriendTile extends StatelessWidget {
  final UserCard user;
  final bool isAdded;
  final VoidCallback onAdd;
  final VoidCallback onDismiss;

  const _FriendTile({
    required this.user,
    required this.isAdded,
    required this.onAdd,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final avatarUrl = (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${user.avatarUrl}'
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          // Avatar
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
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : null,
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
                    color: Colors.white.withOpacity(0.45),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Add button
          GestureDetector(
            onTap: isAdded ? null : onAdd,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              decoration: BoxDecoration(
                color: isAdded
                    ? Colors.white.withOpacity(0.08)
                    : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: isAdded
                    ? Border.all(color: Colors.white.withOpacity(0.15))
                    : null,
              ),
              child: Text(
                isAdded ? 'Added' : 'Add',
                style: TextStyle(
                  color: isAdded
                      ? Colors.white.withOpacity(0.4)
                      : AppColors.primaryDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Dismiss button
          GestureDetector(
            onTap: onDismiss,
            child: Icon(Icons.close_rounded,
                size: 20, color: Colors.white.withOpacity(0.3)),
          ),
        ],
      ),
    );
  }
}
