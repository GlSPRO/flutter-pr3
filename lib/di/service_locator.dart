import 'package:get_it/get_it.dart';

import '../network/dio_client.dart';
import '../features/jokes/jokes_service.dart';
import '../features/quotes/quotes_service.dart';
import '../features/dictionary/dictionary_service.dart';

final sl = GetIt.instance;

void setupDependencies() {
  const baseUrl = 'https://api.api-ninjas.com/v1';
  const apiKey = 'VhJM3XAPKrBTU9limyidZutYLyGyD080xiJsXr8o';

  sl.registerLazySingleton<DioClient>(
    () => DioClient(baseUrl: baseUrl, apiKey: apiKey),
  );

  sl.registerLazySingleton<JokesService>(() => JokesService(sl<DioClient>()));
  sl.registerLazySingleton<QuotesService>(() => QuotesService(sl<DioClient>()));
  sl.registerLazySingleton<DictionaryService>(
    () => DictionaryService(sl<DioClient>()),
  );
}
