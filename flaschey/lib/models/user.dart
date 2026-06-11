/// Representasi user dasar (dipakai untuk auth & profile sendiri).
class AppUser {
  final int id;
  final String name;
  final String username;
  final String? email;
  final String? avatarUrl;
  final int streakCount;
  final String? lastTrinkDate;

  AppUser({
    required this.id,
    required this.name,
    required this.username,
    this.email,
    this.avatarUrl,
    this.streakCount = 0,
    this.lastTrinkDate,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      username: json['username'] as String? ?? '',
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      streakCount: json['streak_count'] as int? ?? 0,
      lastTrinkDate: json['last_trink_date'] as String?,
    );
  }

  /// Inisial untuk avatar fallback (mis. "Faris" -> "F").
  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}

/// Kartu user ringkas (dipakai untuk list friends/followers/leaderboard/dll).
class UserCard {
  final int id;
  final String name;
  final String username;
  final String? avatarUrl;
  final int streakCount;
  final String? friendship; // none | friends | request_sent | request_received

  UserCard({
    required this.id,
    required this.name,
    required this.username,
    this.avatarUrl,
    this.streakCount = 0,
    this.friendship,
  });

  factory UserCard.fromJson(Map<String, dynamic> json) {
    return UserCard(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      username: json['username'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      streakCount: json['streak_count'] as int? ?? 0,
      friendship: json['friendship'] as String?,
    );
  }

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}
