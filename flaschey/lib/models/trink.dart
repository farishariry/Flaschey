import 'comment.dart';
import 'tumbler.dart';
import 'user.dart';

class Trink {
  final int id;
  final int mlAmount;
  final String? photoUrl;
  final bool isPinned;
  final String postedAt;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final TumblerRef? tumbler;
  final UserCard user;
  final List<TrinkComment> comments;

  Trink({
    required this.id,
    required this.mlAmount,
    this.photoUrl,
    this.isPinned = false,
    required this.postedAt,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
    this.tumbler,
    required this.user,
    this.comments = const [],
  });

  factory Trink.fromJson(Map<String, dynamic> json) {
    return Trink(
      id: json['id'] as int,
      mlAmount: json['ml_amount'] as int? ?? 0,
      photoUrl: json['photo_url'] as String?,
      isPinned: json['is_pinned'] as bool? ?? false,
      postedAt: json['posted_at'] as String? ?? '',
      likesCount: json['likes_count'] as int? ?? 0,
      commentsCount: json['comments_count'] as int? ?? 0,
      isLiked: json['is_liked'] as bool? ?? false,
      tumbler: json['tumbler'] != null
          ? TumblerRef.fromJson(json['tumbler'] as Map<String, dynamic>)
          : null,
      user: UserCard.fromJson(json['user'] as Map<String, dynamic>),
      comments: (json['comments'] as List<dynamic>? ?? [])
          .map((e) => TrinkComment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Trink copyWith({
    bool? isLiked,
    int? likesCount,
    int? commentsCount,
    bool? isPinned,
    List<TrinkComment>? comments,
  }) {
    return Trink(
      id: id,
      mlAmount: mlAmount,
      photoUrl: photoUrl,
      isPinned: isPinned ?? this.isPinned,
      postedAt: postedAt,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
      tumbler: tumbler,
      user: user,
      comments: comments ?? this.comments,
    );
  }
}

/// Item kecil untuk leaderboard (lebih ringkas dari Trink).
class LeaderboardEntry {
  final int rank;
  final int userId;
  final String name;
  final String username;
  final String? avatarUrl;
  final int streakCount;
  final int totalMl;

  LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.name,
    required this.username,
    this.avatarUrl,
    this.streakCount = 0,
    required this.totalMl,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: json['rank'] as int,
      userId: json['user_id'] as int,
      name: json['name'] as String? ?? '',
      username: json['username'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      streakCount: json['streak_count'] as int? ?? 0,
      totalMl: json['total_ml'] as int? ?? 0,
    );
  }

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}
