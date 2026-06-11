import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../models/trink.dart';
import '../../../services/api_config.dart';
import '../../../services/trink_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import 'comment_sheet.dart';

class BerealPostCard extends StatefulWidget {
  final Trink trink;
  const BerealPostCard({super.key, required this.trink});

  @override
  State<BerealPostCard> createState() => _BerealPostCardState();
}

class _BerealPostCardState extends State<BerealPostCard> {
  late Trink _trink;
  bool _likeBusy = false;

  @override
  void initState() {
    super.initState();
    _trink = widget.trink;
  }

  @override
  void didUpdateWidget(covariant BerealPostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trink.id != widget.trink.id) {
      _trink = widget.trink;
    }
  }

  Future<void> _toggleLike() async {
    if (_likeBusy) return;

    final wasLiked = _trink.isLiked;
    final prevCount = _trink.likesCount;

    setState(() {
      _likeBusy = true;
      _trink = _trink.copyWith(
        isLiked: !wasLiked,
        likesCount: wasLiked ? prevCount - 1 : prevCount + 1,
      );
    });

    try {
      final (liked, likesCount) = await TrinkService.instance.toggleLike(_trink.id);
      if (mounted) {
        setState(() => _trink = _trink.copyWith(isLiked: liked, likesCount: likesCount));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _trink = _trink.copyWith(isLiked: wasLiked, likesCount: prevCount));
      }
    } finally {
      if (mounted) setState(() => _likeBusy = false);
    }
  }

  void _openComments() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommentSheet(
        trink: _trink,
        onCommentAdded: (comment) {
          setState(() {
            _trink = _trink.copyWith(
              comments: [..._trink.comments, comment],
              commentsCount: _trink.commentsCount + 1,
            );
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trink = _trink;
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth - 32; // margin 16 kiri & kanan
    final photoHeight = cardWidth * (4 / 3); // aspek ratio 3:4 (portrait)

    String timeAgo = '';
    try {
      timeAgo = timeago.format(DateTime.parse(trink.postedAt).toLocal());
    } catch (_) {}

    final photoUrl = (trink.photoUrl != null && trink.photoUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${trink.photoUrl}'
        : null;

    final avatarUrl = (trink.user.avatarUrl != null && trink.user.avatarUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${trink.user.avatarUrl}'
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── User info ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: Colors.white.withOpacity(0.15),
                  backgroundImage: avatarUrl != null
                      ? CachedNetworkImageProvider(avatarUrl)
                      : null,
                  child: avatarUrl == null
                      ? Text(
                          trink.user.initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trink.user.name,
                        style: AppTextStyles.labelLarge.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        timeAgo,
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  Icons.more_horiz_rounded,
                  color: Colors.white.withOpacity(0.4),
                  size: 20,
                ),
              ],
            ),
          ),

          // ── Foto 4:3 ─────────────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: cardWidth,
              height: photoHeight,
              color: AppColors.surfaceVariant,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Foto trink
                  if (photoUrl != null)
                    CachedNetworkImage(
                      imageUrl: photoUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Center(
                        child: Icon(
                          Icons.camera_front_rounded,
                          size: 48,
                          color: Colors.white.withOpacity(0.12),
                        ),
                      ),
                      errorWidget: (context, url, error) => Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 48,
                          color: Colors.white.withOpacity(0.12),
                        ),
                      ),
                    )
                  else
                    Center(
                      child: Icon(
                        Icons.camera_front_rounded,
                        size: 48,
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ),

                  // Gradient overlay bawah
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: photoHeight * 0.35,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.55),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),

                  // ML info — kiri bawah
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: _overlayChip(
                      icon: Icons.water_drop_rounded,
                      label: '${trink.mlAmount} ml',
                    ),
                  ),

                  // Tumbler — kanan bawah
                  if (trink.tumbler != null)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: _overlayChip(
                        icon: Icons.local_drink_rounded,
                        label: trink.tumbler!.name,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Footer: like + komentar ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _toggleLike,
                  child: Row(
                    children: [
                      Icon(
                        trink.isLiked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 18,
                        color: trink.isLiked
                            ? AppColors.error
                            : Colors.white.withOpacity(0.5),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${trink.likesCount}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 18),

                GestureDetector(
                  onTap: _openComments,
                  child: Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 16,
                        color: Colors.white.withOpacity(0.5),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${trink.commentsCount} comments',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _overlayChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white.withOpacity(0.85)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
