import 'package:dio/dio.dart';

import '../../network/dio_client.dart';

class QuoteItem {
  QuoteItem({
    required this.quote,
    required this.author,
    required this.category,
  });

  final String quote;
  final String author;
  final String category;

  factory QuoteItem.fromJson(Map<String, dynamic> json) => QuoteItem(
        quote: (json['quote'] ?? '') as String,
        author: (json['author'] ?? '') as String,
        category: (json['category'] ?? '') as String,
      );
}

class QuotesService {
  QuotesService(this._client);
  final DioClient _client;

  // API Ninjas free plan does not allow category filter for /quotes.
  bool _categorySupported = true;

  Future<List<QuoteItem>> fetchQuotes({
    required String category,
    int limit = 10,
  }) async {
    final count = limit < 1 ? 1 : limit;
    final responses = await Future.wait(
      List.generate(count, (_) => _fetchOne(category)),
    );

    return responses
        .expand((res) => (res.data as List<dynamic>))
        .map((e) => QuoteItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Response<dynamic>> _fetchOne(String category) async {
    final useCategory = _categorySupported && category.isNotEmpty;
    final params = useCategory ? {'category': category} : <String, dynamic>{};

    try {
      return await _client.dio.get('/quotes', queryParameters: params);
    } on DioException catch (e) {
      final isPremiumCategoryError =
          e.response?.statusCode == 400 &&
          (e.response?.data
                  ?.toString()
                  .contains('category parameter is for premium subscribers only') ??
              false);

      if (isPremiumCategoryError) {
        _categorySupported = false;
        return _client.dio.get('/quotes');
      }
      rethrow;
    }
  }
}
