import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// Card untuk satu post Trink di feed
class TrinkPostCard extends StatefulWidget {
  final Map<String, dynamic> post;

  const TrinkPostCard({super.key, required this.post});

  @override
  State<TrinkPostCard> createState() => _TrinkPostCardState();
}

class _TrinkPostCardState extends State<TrinkPostCard> {
  bool _showReactionPicker = false;

  final List<String> _availableReactions = ['💧', '🔥', '🏆', '😂', '👏', '❤️'];

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final reactions = post['reactions'] as Map<String, dynamic>;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: avatar + nama + waktu
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary.withOpacity(0.2),
                  child: Text(
                    (post['displayName'] as String).substring(0, 1),
                    style: AppTextStyles.h4.copyWith(color: AppColors.primary),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            post['displayName'],
                            style: AppTextStyles.labelLarge,
                          ),
                          const SizedBox(width: 6),
                          // Streak badge
                          if ((post['streak'] as int) > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.streakFire.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('🔥', style: TextStyle(fontSize: 10)),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${post['streak']}',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.streakFire,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            '@${post['username']}',
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(width: 6),
                          Text('·', style: AppTextStyles.caption),
                          const SizedBox(width: 6),
                          Text(
                            post['timeAgo'],
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Late indicator
                if (post['isLate'])
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${post['lateMinutes']} mnt terlambat',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Foto Trink (placeholder — nanti pakai foto asli)
          Container(
            width: double.infinity,
            height: 280,
            color: AppColors.surfaceVariant,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Placeholder kalau belum ada foto
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.water_drop_rounded,
                        size: 48,
                        color: AppColors.primary.withOpacity(0.4),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Foto Trink',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),

                // Info ml di pojok kanan bawah
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.water_drop_rounded,
                          color: AppColors.primary,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post['ml']} ml',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Nama tumbler di pojok kiri bawah
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_drink_outlined,
                          color: AppColors.secondary,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          post['tumblerName'],
                          style: AppTextStyles.labelSmall.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Reactions & Comments
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Tombol tambah reaksi
                    GestureDetector(
                      onTap: () => setState(
                        () => _showReactionPicker = !_showReactionPicker,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Text('+ 😊', style: TextStyle(fontSize: 14)),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Existing reactions
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: reactions.entries.map((e) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  '${e.key} ${e.value}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    // Komentar
                    GestureDetector(
                      onTap: () {
                        // TODO: Buka comment sheet
                      },
                      child: Row(
                        children: [
                          const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${post['commentCount']}',
                            style: AppTextStyles.labelMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Reaction picker
                if (_showReactionPicker) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: _availableReactions.map((emoji) {
                        return GestureDetector(
                          onTap: () {
                            // TODO: Kirim reaksi ke API
                            setState(() => _showReactionPicker = false);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
