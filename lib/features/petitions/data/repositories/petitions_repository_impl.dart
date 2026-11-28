import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../api/petitions_api.dart';
import '../dto/petition_dto.dart';
import '../../domain/entities/petition_entity.dart';
import '../../domain/entities/signature_entity.dart';
import '../../domain/repositories/petitions_repository.dart';

final petitionsApiProvider = Provider<PetitionsApi>((ref) {
  return PetitionsApi(ref.watch(apiClientProvider));
});

final petitionsRepositoryProvider = Provider<PetitionsRepository>((ref) {
  return PetitionsRepositoryImpl(ref.watch(petitionsApiProvider));
});

class PetitionsRepositoryImpl implements PetitionsRepository {
  final PetitionsApi _api;

  PetitionsRepositoryImpl(this._api);

  @override
  Future<PetitionListResponseDto> getPublishedPetitions({
    int page = 1,
    int limit = 20,
    String? visibility,
  }) async {
    return _api.getPublishedPetitions(
      page: page,
      limit: limit,
      visibility: visibility,
    );
  }

  @override
  Future<PetitionEntity> getPetitionById(String id) async {
    return _api.getPetitionById(id);
  }

  @override
  Future<SignatureEntity> signPetition(String petitionId) async {
    return _api.signPetition(petitionId);
  }

  @override
  Future<bool> hasUserSigned(String petitionId) async {
    return _api.hasUserSigned(petitionId);
  }

  @override
  Future<PetitionListResponseDto> getMyPetitions({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    return _api.getMyPetitions(
      page: page,
      limit: limit,
      status: status,
    );
  }

  @override
  Future<PetitionEntity> createPetition(Map<String, dynamic> payload) async {
    return _api.createPetition(payload);
  }

  @override
  Future<PetitionEntity> updatePetition(String petitionId, Map<String, dynamic> payload) async {
    return _api.updatePetition(petitionId, payload);
  }

  @override
  Future<PetitionEntity> publishPetition(String petitionId) async {
    return _api.publishPetition(petitionId);
  }

  @override
  Future<PetitionEntity> closePetition(String petitionId) async {
    return _api.closePetition(petitionId);
  }

  @override
  Future<void> deletePetition(String petitionId) async {
    return _api.deletePetition(petitionId);
  }
}
