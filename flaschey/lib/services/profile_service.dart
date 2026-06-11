import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../models/profile.dart';
import 'api_client.dart';

class ProfileTrinksPage {
  final List<ProfileTrink> data;
  final int currentPage;
  final int lastPage;

  ProfileTrinksPage({required this.data, required this.currentPage, required this.lastPage});

  factory ProfileTrinksPage.fromJson(Map<String, dynamic> json) {
    return ProfileTrinksPage(
      data: (json['data'] as List<dynamic>)
          .map((e) => ProfileTrink.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: json['current_page'] as int? ?? 1,
      lastPage: json['last_page'] as int? ?? 1,
    );
  }
}

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  final _api = ApiClient.instance;

  Future<ProfileData> show(String username) async {
    final res = await _api.get('/users/$username');
    return ProfileData.fromJson(res.data as Map<String, dynamic>);
  }

  Future<ProfileData> update({String? name, String? username}) async {
    final res = await _api.patch('/profile', data: {
      if (name != null) 'name': name,
      if (username != null) 'username': username,
    });
    return ProfileData.fromJson(res.data as Map<String, dynamic>);
  }

  Future<String?> updateAvatar(Uint8List avatarBytes, {String? filename}) async {
    final formData = FormData.fromMap({
      'avatar': MultipartFile.fromBytes(
        avatarBytes,
        filename: filename ?? 'avatar.jpg',
      ),
    });
    final res = await _api.post('/profile/avatar', data: formData);
    return (res.data as Map<String, dynamic>)['avatar_url'] as String?;
  }

  Future<ProfileTrinksPage> myTrinks({int page = 1}) async {
    final res = await _api.get('/profile/trinks', query: {'page': page});
    return ProfileTrinksPage.fromJson(res.data as Map<String, dynamic>);
  }
}
