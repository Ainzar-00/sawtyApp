import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../dto/petition_dto.dart';
import '../../domain/entities/petition_entity.dart';
import '../../domain/entities/signature_entity.dart';

class PetitionsApi {
  final ApiClient _client;

  PetitionsApi(this._client);

  Future<PetitionListResponseDto> getPublishedPetitions({
    int page = 1,
    int limit = 20,
    String? visibility,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (visibility != null && visibility.isNotEmpty && visibility != 'all') {
      queryParams['visibility'] = visibility;
    }

    final response = await _client.get(
      ApiEndpoints.petitions,
      queryParameters: queryParams,
    );

    final data = response.data['data'] as Map<String, dynamic>;
    return PetitionListResponseDto.fromJson(data);
  }

  Future<PetitionEntity> getPetitionById(String id) async {
    final response = await _client.get(ApiEndpoints.petitionById(id));
    final data = response.data['data'] as Map<String, dynamic>;
    final petitionMap = data['petition'] as Map<String, dynamic>;
    return PetitionEntity.fromJson(petitionMap);
  }

  Future<SignatureEntity> signPetition(String petitionId) async {
    final response = await _client.post(
      ApiEndpoints.petitionSign(petitionId),
    );

    final data = response.data['data'] as Map<String, dynamic>;
    final signatureMap = data['signature'] as Map<String, dynamic>;
    return SignatureEntity.fromJson(signatureMap);
  }

  Future<bool> hasUserSigned(String petitionId) async {
    try {
      final response = await _client.get(
        ApiEndpoints.petitionMySignature(petitionId),
      );
      final data = response.data['data'] as Map<String, dynamic>?;
      return data?['signed'] as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<PetitionListResponseDto> getMyPetitions({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }

    final response = await _client.get(
      ApiEndpoints.myPetitions,
      queryParameters: queryParams,
    );

    final data = response.data['data'] as Map<String, dynamic>;
    return PetitionListResponseDto.fromJson(data);
  }

  Future<PetitionEntity> createPetition(Map<String, dynamic> payload) async {
    final response = await _client.post(ApiEndpoints.petitions, data: payload);
    final data = response.data['data'] as Map<String, dynamic>;
    final petitionMap = data['petition'] as Map<String, dynamic>;
    return PetitionEntity.fromJson(petitionMap);
  }

  Future<PetitionEntity> updatePetition(String petitionId, Map<String, dynamic> payload) async {
    final response = await _client.patch(ApiEndpoints.petitionById(petitionId), data: payload);
    final data = response.data['data'] as Map<String, dynamic>;
    final petitionMap = data['petition'] as Map<String, dynamic>;
    return PetitionEntity.fromJson(petitionMap);
  }

  Future<PetitionEntity> publishPetition(String petitionId) async {
    final response = await _client.post(ApiEndpoints.petitionPublish(petitionId));
    final data = response.data['data'] as Map<String, dynamic>;
    final petitionMap = data['petition'] as Map<String, dynamic>;
    return PetitionEntity.fromJson(petitionMap);
  }

  Future<PetitionEntity> closePetition(String petitionId) async {
    final response = await _client.post(ApiEndpoints.petitionClose(petitionId));
    final data = response.data['data'] as Map<String, dynamic>;
    final petitionMap = data['petition'] as Map<String, dynamic>;
    return PetitionEntity.fromJson(petitionMap);
  }

  Future<void> deletePetition(String petitionId) async {
    await _client.delete(ApiEndpoints.petitionById(petitionId));
  }
}
