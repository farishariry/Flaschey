import '../models/user.dart';
import 'api_client.dart';
import 'token_storage.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _api = ApiClient.instance;

  Future<AppUser> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await _api.post('/auth/register', data: {
      'name': name,
      'username': username,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });

    final data = res.data as Map<String, dynamic>;
    await TokenStorage.instance.saveToken(data['token'] as String);
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<AppUser> login({
    required String login,
    required String password,
  }) async {
    final res = await _api.post('/auth/login', data: {
      'login': login,
      'password': password,
    });

    final data = res.data as Map<String, dynamic>;
    await TokenStorage.instance.saveToken(data['token'] as String);
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } catch (_) {
      // Tetap hapus token lokal walau request gagal
    } finally {
      await TokenStorage.instance.clearToken();
    }
  }

  Future<AppUser> me() async {
    final res = await _api.get('/auth/me');
    final data = res.data as Map<String, dynamic>;
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<bool> hasToken() async {
    final token = await TokenStorage.instance.getToken();
    return token != null && token.isNotEmpty;
  }
}
