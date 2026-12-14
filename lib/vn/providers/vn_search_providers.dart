import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/app_storage.dart';
import '../../settings/providers/settings_provider.dart';
import '../models/visual_novel.dart';
import 'vn_core_providers.dart';
import 'search_category_providers.dart';
import 'vn_filter_providers.dart';
import 'vn_list_providers.dart';
import '../../core/utils/error_utils.dart';

class SearchScreenQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;
}

final searchScreenQueryProvider =
    NotifierProvider<SearchScreenQueryNotifier, String>(
      SearchScreenQueryNotifier.new,
    );

const defaultSearchFilters = (
  filters: VnFilterState(minRating: 0, minVotes: 0),
  sort: VnSortState.relevance,
);

class SearchFiltersNotifier extends Notifier<VnFilterSelection> {
  @override
  VnFilterSelection build() => defaultSearchFilters;

  void apply(VnFilterSelection selection) => state = selection;
}

final searchFiltersProvider =
    NotifierProvider<SearchFiltersNotifier, VnFilterSelection>(
      SearchFiltersNotifier.new,
    );

// Count individual choices even when VNDB groups them into one release query.
final searchFilterCountProvider = Provider.autoDispose<int>((ref) {
  final (:filters, :sort) = ref.watch(searchFiltersProvider);
  final hideSexualContent = ref.watch(
    settingsProvider.select((settings) => settings.blurSexualContent),
  );
  final tags = filters.tags.followedBy(filters.excludedTags);
  final visibleTags = tags.where(
    (tag) => !hideSexualContent || tag.category != 'ero',
  );

  return filters.lang.length +
      filters.originalLanguages.length +
      filters.platform.length +
      filters.releaseTypes.length +
      filters.length.length +
      filters.devStatus.length +
      visibleTags.length +
      (filters.minRating > 0 ? 1 : 0) +
      (filters.minVotes > 0 ? 1 : 0) +
      (filters.releasedFrom != null || filters.releasedTo != null ? 1 : 0) +
      (sort == defaultSearchFilters.sort ? 0 : 1);
});

// A null request keeps recents visible and never fetches the whole catalog.
final vnSearchRequestProvider = Provider((ref) {
  if (ref.watch(searchCategoryProvider) != SearchCategory.novels) {
    return null;
  }

  final term = ref.watch(
    searchScreenQueryProvider.select((text) => text.trim()),
  );
  final selection = ref.watch(searchFiltersProvider);
  final filters = selection.filters;
  final hasTags = filters.tags.isNotEmpty || filters.excludedTags.isNotEmpty;
  final settings = ref.watch(
    settingsProvider.select(
      (settings) => (
        disableExplicitContent: settings.disableExplicitContent,
        blurSexualContent: hasTags && settings.blurSexualContent,
        spoilerLevel: hasTags ? settings.spoilerLevel : 0,
      ),
    ),
  );
  final predicates = filters.buildQuery(
    query: term,
    spoilerLevel: settings.spoilerLevel,
    hideSexualContent: settings.blurSexualContent,
  );
  final automatic = selection.sort == VnSortState.relevance;

  if (predicates.isEmpty && automatic) {
    return null;
  }

  return (
    term: term,
    filters: predicates,
    sort: automatic && term.isEmpty
        ? const VnSortState(field: 'rating')
        : selection.sort,
    disableExplicitContent: settings.disableExplicitContent,
  );
});

class VnSearchNotifier extends Notifier<VnListState> {
  int _requestGeneration = 0;
  String? _lastTerm;

  @override
  VnListState build() {
    final request = ref.watch(vnSearchRequestProvider);
    final termChanged = _lastTerm != request?.term;

    _lastTerm = request?.term;
    ref.onDispose(() => _requestGeneration++);

    if (request == null) {
      return VnListState.initial();
    }

    final delay = termChanged && request.term.isNotEmpty
        ? const Duration(milliseconds: 500)
        : Duration.zero;
    final timer = Timer(delay, resetAndFetch);

    ref.onDispose(timer.cancel);

    return VnListState.initial().copyWith(isLoading: true);
  }

  Future<void> fetchVns() async {
    final request = ref.read(vnSearchRequestProvider);

    if (request == null ||
        state.isLoading ||
        state.isLoadMore ||
        state.errorMessage != null ||
        !state.hasMore) {
      return;
    }

    final requestGeneration = _requestGeneration;
    final isInitial = state.vns.isEmpty;

    if (isInitial) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    } else {
      state = state.copyWith(isLoadMore: true);
    }

    final currentPage = state.page;
    final repository = ref.read(publicVnRepositoryProvider);

    try {
      final response = await repository.getVisualNovels(
        filters: request.filters,
        page: currentPage,
        sort: request.sort.field,
        reverse: request.sort.descending,
        disableExplicitContentFilter: request.disableExplicitContent,
      );

      if (!ref.mounted || requestGeneration != _requestGeneration) {
        return;
      }

      final List<VisualNovel> allVns = response['vns'] as List<VisualNovel>;
      final bool hasMore = response['hasMore'] as bool;

      state = state.copyWith(
        vns: isInitial ? allVns : [...state.vns, ...allVns],
        isLoading: false,
        isLoadMore: false,
        hasMore: hasMore,
        page: currentPage + 1,
      );
    } catch (e) {
      if (!ref.mounted || requestGeneration != _requestGeneration) {
        return;
      }

      state = state.copyWith(
        isLoading: false,
        isLoadMore: false,
        errorMessage: cleanErrorMessage(e),
      );
    }
  }

  Future<void> retry() {
    state = state.copyWith(errorMessage: null);
    return fetchVns();
  }

  Future<void> resetAndFetch() async {
    _requestGeneration++;
    state = VnListState.initial();
    await fetchVns();
  }
}

final vnSearchProvider = NotifierProvider<VnSearchNotifier, VnListState>(
  VnSearchNotifier.new,
);

class RecentlyOpenedSearchNotifier extends Notifier<List<VisualNovel>> {
  static const String _key = 'recently_opened_search_vns';
  static const String _disableExplicitContentKey =
      'recently_opened_search_disable_explicit_content';

  @override
  List<VisualNovel> build() {
    final disableExplicitContent = ref.watch(
      settingsProvider.select((settings) => settings.disableExplicitContent),
    );

    try {
      if (!_canUseCachedRecents(
        disableExplicitContent: disableExplicitContent,
      )) {
        return const [];
      }

      final box = AppStorage.mainBox;
      final String? jsonStr = box.get(_key) as String?;

      if (jsonStr != null) {
        final List<dynamic> jsonList = jsonDecode(jsonStr);

        return jsonList
            .map((e) => VisualNovel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (error, stackTrace) {
      developer.log(
        'Failed to load recently opened search VNs.',
        name: 'RecentlyOpenedSearchNotifier',
        error: error,
        stackTrace: stackTrace,
      );
    }

    return const [];
  }

  Future<void> addVn(VisualNovel vn) async {
    final disableExplicitContent = ref.read(
      settingsProvider.select((settings) => settings.disableExplicitContent),
    );
    final list = List<VisualNovel>.from(state);

    list.removeWhere((item) => item.id == vn.id);
    list.insert(0, vn);
    if (list.length > 20) {
      list.removeLast();
    }
    state = list;

    try {
      final box = AppStorage.mainBox;
      final String jsonStr = jsonEncode(list.map((e) => e.toJson()).toList());

      await box.put(_key, jsonStr);
      await box.put(_disableExplicitContentKey, disableExplicitContent);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to save recently opened search VNs.',
        name: 'RecentlyOpenedSearchNotifier',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> clear() async {
    state = const [];
    try {
      final box = AppStorage.mainBox;

      await box.delete(_key);
      await box.delete(_disableExplicitContentKey);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to clear recently opened search VNs.',
        name: 'RecentlyOpenedSearchNotifier',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  bool _canUseCachedRecents({
    required bool disableExplicitContent,
  }) {
    if (!disableExplicitContent) {
      return true;
    }

    return (AppStorage.mainBox.get(_disableExplicitContentKey) as bool?) ??
        false;
  }
}

final recentlyOpenedSearchProvider =
    NotifierProvider<RecentlyOpenedSearchNotifier, List<VisualNovel>>(
      RecentlyOpenedSearchNotifier.new,
    );
