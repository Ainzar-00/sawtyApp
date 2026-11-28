import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/search_results_entity.dart';
import '../api/search_api.dart';

final searchApiProvider = Provider<SearchApi>((ref) {
  return SearchApi(ref.watch(apiClientProvider));
});

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(searchApiProvider));
});

class SearchRepository {
  final SearchApi _api;

  SearchRepository(this._api);

  Future<SearchResultsEntity> search({
    required String query,
    String type = 'all',
    int limit = 20,
  }) {
    return _api.search(query: query, type: type, limit: limit);
  }
}
