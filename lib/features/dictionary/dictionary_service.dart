import '../../network/dio_client.dart';

class DictionaryResult {
  DictionaryResult({required this.word, required this.definition});

  final String word;
  final String definition;

  factory DictionaryResult.fromJson(Map<String, dynamic> json) =>
      DictionaryResult(
        word: (json['word'] ?? '') as String,
        definition: (json['definition'] ?? '') as String,
      );
}

class DictionaryService {
  DictionaryService(this._client);
  final DioClient _client;

  Future<List<DictionaryResult>> search(String word) async {
    final res = await _client.dio.get(
      '/dictionary',
      queryParameters: {'word': word.trim()},
    );

    final data = res.data as List<dynamic>;
    return data
        .map((e) => DictionaryResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
