import '../models/user.dart';
import 'api_client.dart';

class FriendshipService {
  FriendshipService._();
  static final FriendshipService instance = FriendshipService._();

  final _api = ApiClient.instance;

  Future<List<UserCard>> _list(String path, {Map<String, dynamic>? query}) async {
    final res = await _api.get(path, query: query);
    final list = (res.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return list.map((e) => UserCard.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<UserCard>> friends() => _list('/friends');

  Future<List<UserCard>> followers() => _list('/friends/followers');

  Future<List<UserCard>> following() => _list('/friends/following');

  Future<List<UserCard>> suggestions() => _list('/friends/suggestions');

  Future<List<UserCard>> search(String query) => _list('/friends/search', query: {'q': query});

  Future<List<UserCard>> pendingRequests() => _list('/friends/requests');

  Future<String> sendRequest(int userId) async {
    final res = await _api.post('/friends/request/$userId');
    return (res.data as Map<String, dynamic>)['status'] as String;
  }

  Future<String> accept(int userId) async {
    final res = await _api.post('/friends/accept/$userId');
    return (res.data as Map<String, dynamic>)['status'] as String;
  }

  Future<void> remove(int userId) async {
    await _api.delete('/friends/$userId');
  }
}
