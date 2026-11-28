import '../../domain/entities/petition_entity.dart';

class PetitionsListState {
  final List<PetitionEntity> petitions;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;
  final String? errorCode;
  final int page;
  final bool hasMore;
  final String selectedFilter; // 'all' | 'public' | 'groups'

  const PetitionsListState({
    this.petitions = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.errorCode,
    this.page = 1,
    this.hasMore = true,
    this.selectedFilter = 'all',
  });

  PetitionsListState copyWith({
    List<PetitionEntity>? petitions,
    bool? isLoading,
    bool? isRefreshing,
    String? errorMessage,
    String? errorCode,
    int? page,
    bool? hasMore,
    String? selectedFilter,
  }) {
    return PetitionsListState(
      petitions: petitions ?? this.petitions,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: errorMessage,
      errorCode: errorCode,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }
}

class PetitionDetailState {
  final PetitionEntity? petition;
  final bool isLoading;
  final bool isSigning;
  final bool hasSigned;
  final String? errorMessage;
  final String? errorCode;
  final bool signSuccess;

  const PetitionDetailState({
    this.petition,
    this.isLoading = false,
    this.isSigning = false,
    this.hasSigned = false,
    this.errorMessage,
    this.errorCode,
    this.signSuccess = false,
  });

  bool get canSign =>
      petition != null &&
      petition!.isOpenForSigning &&
      !hasSigned &&
      !isSigning;

  PetitionDetailState copyWith({
    PetitionEntity? petition,
    bool? isLoading,
    bool? isSigning,
    bool? hasSigned,
    String? errorMessage,
    String? errorCode,
    bool? signSuccess,
  }) {
    return PetitionDetailState(
      petition: petition ?? this.petition,
      isLoading: isLoading ?? this.isLoading,
      isSigning: isSigning ?? this.isSigning,
      hasSigned: hasSigned ?? this.hasSigned,
      errorMessage: errorMessage,
      errorCode: errorCode,
      signSuccess: signSuccess ?? this.signSuccess,
    );
  }
}
