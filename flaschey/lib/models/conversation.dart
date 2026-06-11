class ConversationOtherUser {
  final int id;
  final String name;
  final String username;
  final String? avatarUrl;

  ConversationOtherUser({
    required this.id,
    required this.name,
    required this.username,
    this.avatarUrl,
  });

  factory ConversationOtherUser.fromJson(Map<String, dynamic> json) {
    return ConversationOtherUser(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      username: json['username'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}

class LatestMessage {
  final String body;
  final String sentAt;
  final bool isMine;

  LatestMessage({required this.body, required this.sentAt, required this.isMine});

  factory LatestMessage.fromJson(Map<String, dynamic> json) {
    return LatestMessage(
      body: json['body'] as String? ?? '',
      sentAt: json['sent_at'] as String? ?? '',
      isMine: json['is_mine'] as bool? ?? false,
    );
  }
}

class Conversation {
  final int id;
  final ConversationOtherUser otherUser;
  final LatestMessage? latestMessage;
  final int unreadCount;
  final String updatedAt;

  Conversation({
    required this.id,
    required this.otherUser,
    this.latestMessage,
    this.unreadCount = 0,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as int,
      otherUser: ConversationOtherUser.fromJson(json['other_user'] as Map<String, dynamic>),
      latestMessage: json['latest_message'] != null
          ? LatestMessage.fromJson(json['latest_message'] as Map<String, dynamic>)
          : null,
      unreadCount: json['unread_count'] as int? ?? 0,
      updatedAt: json['updated_at'] as String? ?? '',
    );
  }
}

class ChatMessage {
  final int id;
  final String body;
  final bool isMine;
  final String? readAt;
  final String createdAt;

  ChatMessage({
    required this.id,
    required this.body,
    required this.isMine,
    this.readAt,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as int,
      body: json['body'] as String? ?? '',
      isMine: json['is_mine'] as bool? ?? false,
      readAt: json['read_at'] as String?,
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}
