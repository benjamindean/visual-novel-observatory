import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/visual_novel.dart';
import 'vn_core_providers.dart';
import '../../core/utils/error_utils.dart';
import '../../settings/providers/settings_provider.dart';

class VnListState {
  final List<VisualNovel> vns;
  final bool isLoading;
  final bool isLoadMore;
  final bool hasMore;
  final String? errorMessage;
  final int page;

  VnListState({
    required this.vns,
    required this.isLoading,
    required this.isLoadMore,
    required this.hasMore,
    this.errorMessage,
    required this.page,
  });

  factory VnListState.initial() {
    return VnListState(
      vns: [],
      isLoading: false,
      isLoadMore: false,
      hasMore: true,
      page: 1,
    );
  }

  VnListState copyWith({
    List<VisualNovel>? vns,
    bool? isLoading,
    bool? isLoadMore,
    bool? hasMore,
    String? errorMessage,
    int? page,
  }) {
    return VnListState(
      vns: vns ?? this.vns,
      isLoading: isLoading ?? this.isLoading,
      isLoadMore: isLoadMore ?? this.isLoadMore,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage,
      page: page ?? this.page,
    );
  }
}

class VnListByTagNotifier extends Notifier<VnListState> {
  final String _tagId;
  int _requestGeneration = 0;

  VnListByTagNotifier(this._tagId);

  @override
  VnListState build() {
    Future.microtask(() => fetchVns());

    ref.listen<int>(
      settingsProvider.select((settings) => settings.spoilerLevel),
      (previous, next) {
        _requestGeneration++;
        Future.microtask(() => resetAndFetch());
      },
    );

    ref.listen<bool>(
      settingsProvider.select((settings) => settings.disableExplicitContent),
      (previous, next) {
        _requestGeneration++;
        Future.microtask(() => resetAndFetch());
      },
    );

    return VnListState.initial();
  }

  Future<void> fetchVns() async {
    if (!ref.mounted ||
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
    final spoilerLevel = ref.read(
      settingsProvider.select((settings) => settings.spoilerLevel),
    );
    final disableExplicitContent = ref.read(
      settingsProvider.select((settings) => settings.disableExplicitContent),
    );

    try {
      final response = await repository.getVisualNovelsByTag(
        tagId: _tagId,
        spoilerLevel: spoilerLevel,
        page: currentPage,
        disableExplicitContentFilter: disableExplicitContent,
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

  Future<void> retry() async {
    if (!ref.mounted) {
      return;
    }

    state = state.copyWith(errorMessage: null);
    await fetchVns();
  }

  Future<void> resetAndFetch() async {
    if (!ref.mounted) {
      return;
    }

    _requestGeneration++;
    state = VnListState.initial();
    await fetchVns();
  }
}

final vnListByTagProvider = NotifierProvider.autoDispose
    .family<VnListByTagNotifier, VnListState, String>(
      VnListByTagNotifier.new,
    );

class VnListByDeveloperNotifier extends Notifier<VnListState> {
  final String _developerId;
  int _requestGeneration = 0;

  VnListByDeveloperNotifier(this._developerId);

  @override
  VnListState build() {
    Future.microtask(() => fetchVns());

    ref.listen<bool>(
      settingsProvider.select((settings) => settings.disableExplicitContent),
      (previous, next) {
        _requestGeneration++;
        Future.microtask(() => resetAndFetch());
      },
    );

    return VnListState.initial();
  }

  Future<void> fetchVns() async {
    if (!ref.mounted ||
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
    final disableExplicitContent = ref.read(
      settingsProvider.select((settings) => settings.disableExplicitContent),
    );

    try {
      final response = await repository.getVisualNovelsByDeveloper(
        developerId: _developerId,
        page: currentPage,
        disableExplicitContentFilter: disableExplicitContent,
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

  Future<void> retry() async {
    if (!ref.mounted) {
      return;
    }

    state = state.copyWith(errorMessage: null);
    await fetchVns();
  }

  Future<void> resetAndFetch() async {
    if (!ref.mounted) {
      return;
    }

    _requestGeneration++;
    state = VnListState.initial();
    await fetchVns();
  }
}

final vnListByDeveloperProvider = NotifierProvider.autoDispose
    .family<VnListByDeveloperNotifier, VnListState, String>(
      VnListByDeveloperNotifier.new,
    );
