import '../../network/dio_client.dart';

class JokesService {
  JokesService(this._client);
  final DioClient _client;

  Future<List<String>> fetchDadJokes({int limit = 1}) async {
    final count = limit < 1 ? 1 : limit;
    final responses = await Future.wait(
      List.generate(count, (_) => _client.dio.get('/jokes')),
    );

    return responses.map((res) {
      final data = res.data as List<dynamic>;
      final item = data.first as Map<String, dynamic>;
      return (item['joke'] ?? '') as String;
    }).toList();
  }
}
