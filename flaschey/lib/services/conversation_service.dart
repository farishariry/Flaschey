import '../models/conversation.dart';
import 'api_client.dart';

class MessagesPage {
  final ConversationOtherUser otherUser;
  final List<ChatMessage> data;
  final int currentPage;
  final int lastPage;

  MessagesPage({
    required this.otherUser,
    required this.data,
    required this.currentPage,
    required this.lastPage,
  });

  factory MessagesPage.fromJson(Map<String, dynamic> json) {
    return MessagesPage(
      otherUser: ConversationOtherUser.fromJson(json['other_user'] as Map<String, dynamic>),
      data: (json['data'] as List<dynamic>)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: json['current_page'] as int? ?? 1,
      lastPage: json['last_page'] as int? ?? 1,
    );
  }
}

class ConversationService {
  ConversationService._();
  static final ConversationService instance = ConversationService._();

  final _api = ApiClient.instance;

  Future<List<Conversation>> index() async {
    final res = await _api.get('/inbox');
    final list = (res.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return list.map((e) => Conversation.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Mulai atau cari DM yang sudah ada dengan user lain. Mengembalikan conversation_id.
  Future<int> start(int userId) async {
    final res = await _api.post('/inbox/start', data: {'user_id': userId});
    return (res.data as Map<String, dynamic>)['conversation_id'] as int;
  }

  Future<MessagesPage> messages(int conversationId, {int page = 1}) async {
    final res = await _api.get('/inbox/$conversationId', query: {'page': page});
    return MessagesPage.fromJson(res.data as Map<String, dynamic>);
  }

  Future<ChatMessage> send(int conversationId, String body) async {
    final res = await _api.post('/inbox/$conversationId/messages', data: {'body': body});
    return ChatMessage.fromJson(res.data as Map<String, dynamic>);
  }
}
