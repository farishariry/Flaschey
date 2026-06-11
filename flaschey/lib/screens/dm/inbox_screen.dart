import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/conversation.dart';
import '../../routes/app_router.dart';
import '../../services/api_config.dart';
import '../../services/api_exception.dart';
import '../../services/conversation_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  List<Conversation> _conversations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final conversations = await ConversationService.instance.index();
      if (!mounted) return;
      setState(() {
        _conversations = conversations;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal memuat pesan';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _conversations.where((c) {
      final q = _query.toLowerCase();
      return c.otherUser.name.toLowerCase().contains(q) ||
          c.otherUser.username.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white, size: 20),
          onPressed: () => context.go(AppRoutes.home),
        ),
        title: Text(
          'Messages',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search messages...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                prefixIcon: Icon(Icons.search_rounded,
                    color: Colors.white.withOpacity(0.4), size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded,
                            color: Colors.white.withOpacity(0.4), size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _error != null
                    ? _buildError()
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        child: filtered.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [_buildEmpty()],
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  indent: 76,
                                  color: Colors.white.withOpacity(0.06),
                                ),
                                itemBuilder: (context, index) =>
                                    _ConvoTile(convo: filtered[index]),
                              ),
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

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.only(top: 100),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline_rounded,
                size: 48, color: Colors.white.withOpacity(0.2)),
            const SizedBox(height: 12),
            Text('No conversations yet',
                style: AppTextStyles.h4.copyWith(color: Colors.white)),
            const SizedBox(height: 6),
            Text(
              'Start a chat with your friends.',
              style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white.withOpacity(0.45)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConvoTile extends StatelessWidget {
  final Conversation convo;
  const _ConvoTile({required this.convo});

  @override
  Widget build(BuildContext context) {
    final other = convo.otherUser;
    final avatarUrl = (other.avatarUrl != null && other.avatarUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${other.avatarUrl}'
        : null;
    final latest = convo.latestMessage;
    final unread = convo.unreadCount;

    String timeLabel = '';
    final updatedAt = DateTime.tryParse(convo.updatedAt);
    if (updatedAt != null) {
      timeLabel = timeago.format(updatedAt, locale: 'en_short');
    }

    return InkWell(
      onTap: () => context.push(
        AppRoutes.chat,
        extra: {
          'conversationId': convo.id,
          'name': other.name,
          'username': other.username,
          'avatarUrl': other.avatarUrl,
        },
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primaryDark,
              backgroundImage: avatarUrl != null
                  ? CachedNetworkImageProvider(avatarUrl)
                  : null,
              child: avatarUrl == null
                  ? Text(
                      other.initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),

            const SizedBox(width: 12),

            // Nama + pesan terakhir
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    other.name,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight:
                          unread > 0 ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    latest == null
                        ? 'Say hi 👋'
                        : (latest.isMine
                            ? 'You: ${latest.body}'
                            : latest.body),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: unread > 0
                          ? Colors.white.withOpacity(0.8)
                          : Colors.white.withOpacity(0.4),
                      fontWeight:
                          unread > 0 ? FontWeight.w500 : FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Waktu + unread badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timeLabel,
                  style: AppTextStyles.caption.copyWith(
                    color: unread > 0
                        ? Colors.white.withOpacity(0.7)
                        : Colors.white.withOpacity(0.3),
                  ),
                ),
                const SizedBox(height: 4),
                if (unread > 0)
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$unread',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
