import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/ai_suggestions.dart';

class AiApi {
  final ApiClient _client;

  AiApi(this._client);

  static final Options _aiTimeoutOptions = Options(
    sendTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 35),
  );

  Future<AiPollSuggestion> generatePoll({
    required String topic,
    String? description,
    String? audience,
    int optionCount = 4,
    String language = 'fr',
  }) async {
    final response = await _client.post(
      ApiEndpoints.aiGeneratePoll,
      data: {
        'topic': topic.trim(),
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        if (audience != null && audience.trim().isNotEmpty)
          'audience': audience.trim(),
        'optionCount': optionCount.clamp(2, 10),
        'language': language,
      },
      options: _aiTimeoutOptions,
    );

    final data = response.data['data'] as Map<String, dynamic>? ?? {};
    final suggestion = data['suggestion'] as Map<String, dynamic>? ?? {};
    return AiPollSuggestion.fromJson(suggestion);
  }

  Future<AiPetitionSuggestion> generatePetition({
    required String topic,
    String? problem,
    String? desiredOutcome,
    String? recipient,
    String tone = 'neutral',
    String language = 'fr',
  }) async {
    final response = await _client.post(
      ApiEndpoints.aiGeneratePetition,
      data: {
        'topic': topic.trim(),
        if (problem != null && problem.trim().isNotEmpty)
          'problem': problem.trim(),
        if (desiredOutcome != null && desiredOutcome.trim().isNotEmpty)
          'desiredOutcome': desiredOutcome.trim(),
        if (recipient != null && recipient.trim().isNotEmpty)
          'recipient': recipient.trim(),
        'tone': tone,
        'language': language,
      },
      options: _aiTimeoutOptions,
    );

    final data = response.data['data'] as Map<String, dynamic>? ?? {};
    final suggestion = data['suggestion'] as Map<String, dynamic>? ?? {};
    return AiPetitionSuggestion.fromJson(suggestion);
  }

  Future<AiImprovedTextSuggestion> improveText({
    required String text,
    String action = 'clarity',
    String language = 'fr',
  }) async {
    final response = await _client.post(
      ApiEndpoints.aiImproveText,
      data: {
        'text': text.trim(),
        'action': action,
        'language': language,
      },
      options: _aiTimeoutOptions,
    );

    final data = response.data['data'] as Map<String, dynamic>? ?? {};
    final suggestion = data['suggestion'] as Map<String, dynamic>? ?? {};
    return AiImprovedTextSuggestion.fromJson(suggestion);
  }
}
