import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/show_model.dart';
import '../services/show_service.dart';

final showServiceProvider = Provider<ShowService>((ref) => ShowService());

// ------------------------------------------------- paginated catalog

class ShowsState {
  final List<ShowModel> items;
  final int nextPage;
  final bool loading;
  final bool hasMore;
  final String? error;

  const ShowsState({
    this.items = const [],
    this.nextPage = 0,
    this.loading = false,
    this.hasMore = true,
    this.error,
  });

  ShowsState copyWith({
    List<ShowModel>? items,
    int? nextPage,
    bool? loading,
    bool? hasMore,
    String? error,
    bool clearError = false,
  }) =>
      ShowsState(
        items: items ?? this.items,
        nextPage: nextPage ?? this.nextPage,
        loading: loading ?? this.loading,
        hasMore: hasMore ?? this.hasMore,
        error: clearError ? null : (error ?? this.error),
      );
}

/// Loads the first page on creation, then one more page each time
/// [loadMore] is called (infinite scroll).
class ShowsNotifier extends Notifier<ShowsState> {
  @override
  ShowsState build() {
    Future.microtask(loadMore);
    return const ShowsState();
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final page =
          await ref.read(showServiceProvider).fetchShows(page: state.nextPage);
      state = state.copyWith(
        items: [...state.items, ...page],
        nextPage: state.nextPage + 1,
        hasMore: page.isNotEmpty,
        loading: false,
      );
    } on ShowException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
    }
  }

  Future<void> refresh() async {
    state = const ShowsState();
    await loadMore();
  }
}

final showsProvider =
    NotifierProvider<ShowsNotifier, ShowsState>(ShowsNotifier.new);

// ------------------------------------------------------------- search

/// The active search text. [update] waits until the user stops typing, so the
/// API is not called on every key press.
class SearchQueryNotifier extends Notifier<String> {
  Timer? _debounce;

  @override
  String build() {
    ref.onDispose(() => _debounce?.cancel());
    return '';
  }

  void update(String text) {
    _debounce?.cancel();
    final query = text.trim();
    if (query.isEmpty) {
      state = '';
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () => state = query);
  }

  void clear() {
    _debounce?.cancel();
    state = '';
  }
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

final searchResultsProvider =
    FutureProvider.autoDispose.family<List<ShowModel>, String>(
  (ref, query) => ref.watch(showServiceProvider).searchShows(query),
);

// ------------------------------------------------------------ details

final showDetailsProvider = FutureProvider.autoDispose.family<ShowModel, int>(
  (ref, id) => ref.watch(showServiceProvider).fetchShow(id),
);
