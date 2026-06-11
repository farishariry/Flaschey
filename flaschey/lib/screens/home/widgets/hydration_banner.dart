import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// Banner progres hidrasi di bagian atas home
class HydrationBanner extends StatelessWidget {
  final int currentMl;
  final int targetMl;
  final int trinkCount;
  final VoidCallback onTrinkTap;

  const HydrationBanner({
    super.key,
    required this.currentMl,
    required this.targetMl,
    required this.trinkCount,
    required this.onTrinkTap,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = (currentMl / targetMl).clamp(0.0, 1.0);
    final bool isDone = progress >= 1.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDone
              ? [AppColors.secondary, AppColors.secondaryDark]
              : [AppColors.primary.withOpacity(0.15), AppColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDone ? AppColors.secondary : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isDone ? 'Target tercapai! 🎉' : 'Hidrasi Hari Ini',
                    style: AppTextStyles.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '$currentMl ml',
                        style: AppTextStyles.h2.copyWith(
                          color: isDone ? Colors.white : AppColors.primary,
                        ),
                      ),
                      Text(
                        ' / $targetMl ml',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Tombol Trink
              GestureDetector(
                onTap: onTrinkTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text('Trink!', style: AppTextStyles.buttonSmall),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                isDone ? Colors.white : AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Info kecil
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(progress * 100).round()}% dari target',
                style: AppTextStyles.caption,
              ),
              Text(
                '$trinkCount kali Trink hari ini',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
