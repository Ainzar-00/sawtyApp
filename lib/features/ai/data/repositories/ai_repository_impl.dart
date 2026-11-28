import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/ai_suggestions.dart';
import '../api/ai_api.dart';

final aiApiProvider = Provider<AiApi>((ref) {
  return AiApi(ref.watch(apiClientProvider));
});

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return AiRepository(ref.watch(aiApiProvider));
});

class AiRepository {
  final AiApi _api;

  AiRepository(this._api);

  Future<AiPollSuggestion> generatePoll({
    required String topic,
    String? description,
    String? audience,
    int optionCount = 4,
    String language = 'fr',
  }) {
    return _api.generatePoll(
      topic: topic,
      description: description,
      audience: audience,
      optionCount: optionCount,
      language: language,
    );
  }

  Future<AiPetitionSuggestion> generatePetition({
    required String topic,
    String? problem,
    String? desiredOutcome,
    String? recipient,
    String tone = 'neutral',
    String language = 'fr',
  }) {
    return _api.generatePetition(
      topic: topic,
      problem: problem,
      desiredOutcome: desiredOutcome,
      recipient: recipient,
      tone: tone,
      language: language,
    );
  }

  Future<AiImprovedTextSuggestion> improveText({
    required String text,
    String action = 'clarity',
    String language = 'fr',
  }) {
    return _api.improveText(
      text: text,
      action: action,
      language: language,
    );
  }
}
