class ProfileTrink {
  final int id;
  final String? photoUrl;
  final int mlAmount;
  final String postedAt;
  final int likesCount;
  final bool? isPinned;

  ProfileTrink({
    required this.id,
    this.photoUrl,
    required this.mlAmount,
    required this.postedAt,
    this.likesCount = 0,
    this.isPinned,
  });

  factory ProfileTrink.fromJson(Map<String, dynamic> json) {
    return ProfileTrink(
      id: json['id'] as int,
      photoUrl: json['photo_url'] as String?,
      mlAmount: json['ml_amount'] as int? ?? 0,
      postedAt: json['posted_at'] as String? ?? '',
      likesCount: json['likes_count'] as int? ?? 0,
      isPinned: json['is_pinned'] as bool?,
    );
  }
}

/// Hasil dari GET /users/{username}
class ProfileData {
  final int id;
  final String name;
  final String username;
  final String? avatarUrl;
  final int streakCount;
  final String? lastTrinkDate;
  final int friendsCount;
  final int followersCount;
  final int followingCount;
  final bool isMe;
  final String? friendship; // none | friends | request_sent | request_received
  final List<ProfileTrink> pinnedTrinks;

  ProfileData({
    required this.id,
    required this.name,
    required this.username,
    this.avatarUrl,
    this.streakCount = 0,
    this.lastTrinkDate,
    this.friendsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.isMe = false,
    this.friendship,
    this.pinnedTrinks = const [],
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      username: json['username'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      streakCount: json['streak_count'] as int? ?? 0,
      lastTrinkDate: json['last_trink_date'] as String?,
      friendsCount: json['friends_count'] as int? ?? 0,
      followersCount: json['followers_count'] as int? ?? 0,
      followingCount: json['following_count'] as int? ?? 0,
      isMe: json['is_me'] as bool? ?? false,
      friendship: json['friendship'] as String?,
      pinnedTrinks: (json['pinned_trinks'] as List<dynamic>? ?? [])
          .map((e) => ProfileTrink.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}
