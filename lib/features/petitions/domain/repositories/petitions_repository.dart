import '../entities/petition_entity.dart';
import '../entities/signature_entity.dart';
import '../../data/dto/petition_dto.dart';

abstract class PetitionsRepository {
  Future<PetitionListResponseDto> getPublishedPetitions({
    int page = 1,
    int limit = 20,
    String? visibility,
  });

  Future<PetitionEntity> getPetitionById(String id);

  Future<SignatureEntity> signPetition(String petitionId);

  Future<bool> hasUserSigned(String petitionId);

  Future<PetitionListResponseDto> getMyPetitions({
    int page = 1,
    int limit = 20,
    String? status,
  });

  Future<PetitionEntity> createPetition(Map<String, dynamic> payload);

  Future<PetitionEntity> updatePetition(String petitionId, Map<String, dynamic> payload);

  Future<PetitionEntity> publishPetition(String petitionId);

  Future<PetitionEntity> closePetition(String petitionId);

  Future<void> deletePetition(String petitionId);
}
