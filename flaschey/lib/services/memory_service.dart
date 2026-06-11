import '../models/memory.dart';
import 'api_client.dart';

class MemoryService {
  MemoryService._();
  static final MemoryService instance = MemoryService._();

  final _api = ApiClient.instance;

  Future<List<MemoryMonth>> index() async {
    final res = await _api.get('/memories');
    final list = (res.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return list.map((e) => MemoryMonth.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// [yearMonth] format "YYYY-MM"
  Future<MemoryDetail> show(String yearMonth) async {
    final res = await _api.get('/memories/$yearMonth');
    return MemoryDetail.fromJson(res.data as Map<String, dynamic>);
  }
}
