import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/search_results_entity.dart';

class SearchApi {
  final ApiClient _client;

  SearchApi(this._client);

  Future<SearchResultsEntity> search({
    required String query,
    String type = 'all',
    int limit = 20,
  }) async {
    final response = await _client.get(
      ApiEndpoints.search,
      queryParameters: {
        'q': query.trim(),
        'type': type,
        'limit': limit,
      },
    );

    final data = response.data['data'] as Map<String, dynamic>? ?? {};
    return SearchResultsEntity.fromJson(data);
  }
}
