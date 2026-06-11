import '../models/tumbler.dart';
import 'api_client.dart';

class TumblerService {
  TumblerService._();
  static final TumblerService instance = TumblerService._();

  final _api = ApiClient.instance;

  Future<List<Tumbler>> index() async {
    final res = await _api.get('/tumblers');
    final list = (res.data as Map<String, dynamic>)['data'] as List<dynamic>;
    return list.map((e) => Tumbler.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Tumbler> store({required String name, required int capacityMl}) async {
    final res = await _api.post('/tumblers', data: {
      'name': name,
      'capacity_ml': capacityMl,
    });
    return Tumbler.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> destroy(int id) async {
    await _api.delete('/tumblers/$id');
  }
}
