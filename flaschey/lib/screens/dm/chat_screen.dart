import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/conversation.dart';
import '../../services/api_config.dart';
import '../../services/api_exception.dart';
import '../../services/conversation_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class ChatScreen extends StatefulWidget {
  final int conversationId;
  final String name;
  final String username;
  final String? avatarUrl;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.name,
    required this.username,
    this.avatarUrl,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _hasText = false;

  // Oldest -> newest, ready for display.
  final List<ChatMessage> _messages = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _isSending = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;

  @override
  void initState() {
    super.initState();
    _msgController.addListener(() {
      final has = _msgController.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
    _load();
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final page = await ConversationService.instance.messages(widget.conversationId);
      if (!mounted) return;
      setState(() {
        // API returns newest-first; reverse so the list is oldest -> newest.
        _messages
          ..clear()
          ..addAll(page.data.reversed);
        _currentPage = page.currentPage;
        _lastPage = page.lastPage;
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal memuat pesan';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _currentPage >= _lastPage) return;
    setState(() => _isLoadingMore = true);
    try {
      final page = await ConversationService.instance
          .messages(widget.conversationId, page: _currentPage + 1);
      if (!mounted) return;
      setState(() {
        _messages.insertAll(0, page.data.reversed);
        _currentPage = page.currentPage;
        _lastPage = page.lastPage;
      });
    } catch (_) {
      // Silently ignore - user can try scrolling again.
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _msgController.clear();
    setState(() => _hasText = false);

    try {
      final message = await ConversationService.instance.send(widget.conversationId, text);
      if (!mounted) return;
      setState(() => _messages.add(message));
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      _msgController.text = text;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : 'Gagal mengirim pesan'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarUrl = (widget.avatarUrl != null && widget.avatarUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${widget.avatarUrl}'
        : null;
    final initial = widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primaryDark,
              backgroundImage: avatarUrl != null
                  ? CachedNetworkImageProvider(avatarUrl)
                  : null,
              child: avatarUrl == null
                  ? Text(
                      initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
                ),
                Text(
                  '@${widget.username}',
                  style: AppTextStyles.caption
                      .copyWith(color: Colors.white.withOpacity(0.45)),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _error != null
                    ? _buildError()
                    : _buildMessageList(),
          ),

          // Input bar
          _buildInputBar(context),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_rounded, color: Colors.white.withOpacity(0.3), size: 48),
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withOpacity(0.6)),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _load,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    if (_messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_bubble_outline_rounded,
                size: 44, color: Colors.white.withOpacity(0.15)),
            const SizedBox(height: 12),
            Text('No messages yet',
                style: AppTextStyles.labelLarge
                    .copyWith(color: Colors.white.withOpacity(0.35))),
            const SizedBox(height: 4),
            Text(
              'Say hi to ${widget.name}!',
              style: AppTextStyles.bodySmall
                  .copyWith(color: Colors.white.withOpacity(0.3)),
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels <= 40 &&
            notification.metrics.axis == Axis.vertical) {
          _loadMore();
        }
        return false;
      },
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        itemCount: _messages.length + (_currentPage < _lastPage ? 1 : 0),
        itemBuilder: (context, index) {
          if (_currentPage < _lastPage && index == 0) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: _isLoadingMore
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white54),
                      )
                    : Text('Pull up to load earlier messages',
                        style: AppTextStyles.caption
                            .copyWith(color: Colors.white.withOpacity(0.3))),
              ),
            );
          }

          final i = index - (_currentPage < _lastPage ? 1 : 0);
          final msg = _messages[i];
          final isFirst = i == 0 || _messages[i - 1].isMine != msg.isMine;
          final isLast =
              i == _messages.length - 1 || _messages[i + 1].isMine != msg.isMine;
          return _MessageBubble(message: msg, isFirst: isFirst, isLast: isLast);
        },
      ),
    );
  }

  Widget _buildInputBar(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + bottom),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      child: Row(
        children: [
          // Text field
          Expanded(
            child: TextField(
              controller: _msgController,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
              maxLines: 4,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Message ${widget.name}...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),

          // Send button
          GestureDetector(
            onTap: _hasText && !_isSending ? _sendMessage : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _hasText && !_isSending
                    ? Colors.white
                    : Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: _isSending
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white54),
                    )
                  : Icon(
                      Icons.send_rounded,
                      size: 18,
                      color: _hasText
                          ? AppColors.primaryDark
                          : Colors.white.withOpacity(0.3),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isFirst;
  final bool isLast;

  const _MessageBubble({
    required this.message,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(18);
    const rSmall = Radius.circular(4);

    final borderRadius = message.isMine
        ? BorderRadius.only(
            topLeft: r,
            topRight: isFirst ? r : rSmall,
            bottomLeft: r,
            bottomRight: rSmall,
          )
        : BorderRadius.only(
            topLeft: isFirst ? r : rSmall,
            topRight: r,
            bottomLeft: rSmall,
            bottomRight: r,
          );

    final createdAt = DateTime.tryParse(message.createdAt)?.toLocal();
    final timeStr = createdAt != null ? DateFormat('HH:mm').format(createdAt) : '';

    return Align(
      alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          top: isFirst ? 8 : 2,
          bottom: isLast ? 4 : 0,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        child: Column(
          crossAxisAlignment:
              message.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: message.isMine ? Colors.white : Colors.white.withOpacity(0.12),
                borderRadius: borderRadius,
              ),
              child: Text(
                message.body,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: message.isMine ? AppColors.primaryDark : Colors.white,
                ),
              ),
            ),
            if (isLast)
              Padding(
                padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
                child: Text(
                  timeStr,
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 10,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
