import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../routes/app_router.dart';

// Tipe notifikasi — menentukan avatar yang ditampilkan
enum _NotifType { friend, system, achievement, leaderboard }

class _NotifItem {
  final _NotifType type;
  final String title;
  final String body;
  final String time;
  final bool isUnread;
  // Untuk notif dari teman
  final String? friendName;
  final String? friendUsername;
  // Untuk notif sistem — icon & warna
  final IconData? systemIcon;
  final Color? iconColor;

  const _NotifItem({
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    required this.isUnread,
    this.friendName,
    this.friendUsername,
    this.systemIcon,
    this.iconColor,
  });
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      const _NotifItem(
        type: _NotifType.system,
        title: "Time to Trink!",
        body: "You have 2 minutes to Trink right now.",
        time: "2 min ago",
        isUnread: true,
        systemIcon: Icons.water_drop_rounded,
        iconColor: Color(0xFF4FC3F7),
      ),
      const _NotifItem(
        type: _NotifType.friend,
        title: "Rizki commented on your Trink",
        body: '"Nice tumbler bro!"',
        time: "15 min ago",
        isUnread: true,
        friendName: "Rizki",
        friendUsername: "rizki.aja",
      ),
      const _NotifItem(
        type: _NotifType.friend,
        title: "Aulia commented on your Trink",
        body: '"Your tumbler looks so good!"',
        time: "1 hour ago",
        isUnread: true,
        friendName: "Aulia",
        friendUsername: "aulia.trink",
      ),
      const _NotifItem(
        type: _NotifType.achievement,
        title: "7-Day Streak",
        body: "You've Trinked 7 days in a row. Keep it up!",
        time: "3 hours ago",
        isUnread: false,
        systemIcon: Icons.local_fire_department_rounded,
        iconColor: Color(0xFFFF7043),
      ),
      const _NotifItem(
        type: _NotifType.achievement,
        title: "New badge unlocked",
        body: 'You earned the "7 Day Streak" badge.',
        time: "3 hours ago",
        isUnread: false,
        systemIcon: Icons.workspace_premium_rounded,
        iconColor: Color(0xFFFFD700),
      ),
      const _NotifItem(
        type: _NotifType.leaderboard,
        title: "You're in the top 3!",
        body: "You're currently at #3 on today's leaderboard.",
        time: "5 hours ago",
        isUnread: false,
        systemIcon: Icons.leaderboard_rounded,
        iconColor: Color(0xFFCD7F32),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
          onPressed: () => context.go(AppRoutes.home),
        ),
        title: Text(
          'Notifications',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text(
              'Mark all read',
              style: AppTextStyles.labelMedium.copyWith(
                color: Colors.white.withOpacity(0.55),
              ),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          color: Colors.white.withOpacity(0.06),
          indent: 72,
        ),
        itemBuilder: (context, index) =>
            _NotifTile(item: notifications[index]),
      ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final _NotifItem item;
  const _NotifTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Container(
        color: item.isUnread
            ? Colors.white.withOpacity(0.04)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar / icon
            _buildAvatar(),

            const SizedBox(width: 12),

            // Konten
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: AppTextStyles.labelLarge.copyWith(
                            color: Colors.white,
                            fontWeight: item.isUnread
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (item.isUnread)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(left: 8, top: 4),
                          decoration: const BoxDecoration(
                            color: Color(0xFF4FC3F7),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.body,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withOpacity(0.55),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.time,
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white.withOpacity(0.35),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    // Notif dari teman → tampilkan pfp (initial huruf pertama)
    if (item.type == _NotifType.friend && item.friendName != null) {
      return CircleAvatar(
        radius: 22,
        backgroundColor: AppColors.primaryDark,
        child: Text(
          item.friendName![0],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    // Notif sistem → ikon berwarna dalam lingkaran
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: (item.iconColor ?? Colors.white).withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        item.systemIcon ?? Icons.notifications_rounded,
        color: item.iconColor ?? Colors.white,
        size: 22,
      ),
    );
  }
}
