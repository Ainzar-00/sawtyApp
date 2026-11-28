import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../data/repositories/search_repository_impl.dart';
import '../../domain/entities/search_results_entity.dart';

class SearchState {
  final String query;
  final String type; // 'all' | 'poll' | 'petition' | 'group'
  final SearchResultsEntity results;
  final bool isLoading;
  final String? errorMessage;

  const SearchState({
    this.query = '',
    this.type = 'all',
    this.results = const SearchResultsEntity(),
    this.isLoading = false,
    this.errorMessage,
  });

  bool get hasEnoughChars => query.trim().length >= 2;

  SearchState copyWith({
    String? query,
    String? type,
    SearchResultsEntity? results,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      type: type ?? this.type,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final searchNotifierProvider =
    StateNotifierProvider.autoDispose<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref.watch(searchRepositoryProvider));
});

class SearchNotifier extends StateNotifier<SearchState> {
  final SearchRepository _repository;
  Timer? _debounce;
  int _requestToken = 0;

  SearchNotifier(this._repository) : super(const SearchState());

  void onQueryChanged(String value) {
    state = state.copyWith(query: value, clearError: true);
    _debounce?.cancel();

    final trimmed = value.trim();
    if (trimmed.length < 2) {
      _requestToken++;
      state = state.copyWith(
        results: const SearchResultsEntity(),
        isLoading: false,
        clearError: true,
      );
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 300), () {
      _executeSearch();
    });
  }

  void setType(String type) {
    if (state.type == type) return;
    state = state.copyWith(type: type, clearError: true);
    if (state.hasEnoughChars) {
      _executeSearch();
    }
  }

  Future<void> retry() async {
    if (state.hasEnoughChars) {
      await _executeSearch();
    }
  }

  Future<void> _executeSearch() async {
    final trimmed = state.query.trim();
    if (trimmed.length < 2) return;

    final token = ++_requestToken;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final results = await _repository.search(
        query: trimmed,
        type: state.type,
      );
      if (!mounted || token != _requestToken) return;
      state = state.copyWith(
        results: results,
        isLoading: false,
        clearError: true,
      );
    } on AppException catch (e) {
      if (!mounted || token != _requestToken) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Erreur lors de la recherche. Veuillez réessayer.',
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
