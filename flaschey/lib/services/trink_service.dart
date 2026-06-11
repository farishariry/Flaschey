import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../models/comment.dart';
import '../models/trink.dart';
import 'api_client.dart';

class FeedPage {
  final List<Trink> data;
  final int currentPage;
  final int lastPage;

  FeedPage({required this.data, required this.currentPage, required this.lastPage});

  factory FeedPage.fromJson(Map<String, dynamic> json) {
    return FeedPage(
      data: (json['data'] as List<dynamic>)
          .map((e) => Trink.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: json['current_page'] as int? ?? 1,
      lastPage: json['last_page'] as int? ?? 1,
    );
  }
}

class TrinkService {
  TrinkService._();
  static final TrinkService instance = TrinkService._();

  final _api = ApiClient.instance;

  Future<FeedPage> feed({int page = 1}) async {
    final res = await _api.get('/feed', query: {'page': page});
    return FeedPage.fromJson(res.data as Map<String, dynamic>);
  }

  /// Posting trink baru. [photoBytes] opsional (hasil capture/pick foto,
  /// dikirim sebagai bytes agar kompatibel dengan Flutter Web).
  Future<Trink> store({
    required int mlAmount,
    int? tumblerId,
    Uint8List? photoBytes,
    String? photoFilename,
  }) async {
    final formData = FormData.fromMap({
      'ml_amount': mlAmount,
      if (tumblerId != null) 'tumbler_id': tumblerId,
      if (photoBytes != null)
        'photo': MultipartFile.fromBytes(
          photoBytes,
          filename: photoFilename ?? 'trink.jpg',
        ),
    });

    final res = await _api.post('/trinks', data: formData);
    return Trink.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Trink> show(int id) async {
    final res = await _api.get('/trinks/$id');
    return Trink.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> destroy(int id) async {
    await _api.delete('/trinks/$id');
  }

  Future<bool> togglePin(int id) async {
    final res = await _api.post('/trinks/$id/pin');
    return (res.data as Map<String, dynamic>)['is_pinned'] as bool;
  }

  /// Returns (liked, likesCount)
  Future<(bool, int)> toggleLike(int id) async {
    final res = await _api.post('/trinks/$id/like');
    final data = res.data as Map<String, dynamic>;
    return (data['liked'] as bool, data['likes_count'] as int);
  }

  Future<TrinkComment> addComment(int id, String body) async {
    final res = await _api.post('/trinks/$id/comments', data: {'body': body});
    return TrinkComment.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<LeaderboardEntry>> leaderboardDaily() async {
    final res = await _api.get('/leaderboard/daily');
    final list = (res.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return list.map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<LeaderboardEntry>> leaderboardWeekly() async {
    final res = await _api.get('/leaderboard/weekly');
    final list = (res.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return list.map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>)).toList();
  }
}
