import 'user.dart';

class TrinkComment {
  final int id;
  final String body;
  final String createdAt;
  final UserCard user;

  TrinkComment({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.user,
  });

  factory TrinkComment.fromJson(Map<String, dynamic> json) {
    return TrinkComment(
      id: json['id'] as int,
      body: json['body'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      user: UserCard.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
