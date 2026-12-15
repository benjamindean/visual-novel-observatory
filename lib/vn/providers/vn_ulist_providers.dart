import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/app_storage.dart';
import '../models/visual_novel.dart';
import '../models/vndb_label.dart';
import '../models/vn_ulist_entry.dart';
import '../repository/vn_repository.dart';
import '../utils/library_label_utils.dart';
import '../../auth/providers/auth_provider.dart';
import 'library_sort_provider.dart';
import 'title_preference_provider.dart';
import 'vn_core_providers.dart';
import '../../core/utils/error_utils.dart';

class VnUlistState {
  final VnUlistEntry? entry;
  final bool isLoading;
  final String? errorMessage;

  const VnUlistState({this.entry, this.isLoading = false, this.errorMessage});

  VnUlistState copyWith({
    VnUlistEntry? Function()? entry,
    bool? isLoading,
    String? Function()? errorMessage,
  }) {
    return VnUlistState(
      entry: entry != null ? entry() : this.entry,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}

class UserUlistState {
  final Map<String, VnUlistEntry> entries;
  final bool isLoading;
  final String? errorMessage;
  final String? syncErrorMessage;
  final DateTime? lastSyncedAt;

  const UserUlistState({
    this.entries = const {},
    this.isLoading = false,
    this.errorMessage,
    this.syncErrorMessage,
    this.lastSyncedAt,
  });

  UserUlistState copyWith({
    Map<String, VnUlistEntry>? entries,
    bool? isLoading,
    String? Function()? errorMessage,
    String? Function()? syncErrorMessage,
  }) {
    return UserUlistState(
      entries: entries ?? this.entries,
      lastSyncedAt: lastSyncedAt,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      syncErrorMessage: syncErrorMessage != null
          ? syncErrorMessage()
          : this.syncErrorMessage,
    );
  }
}

class UserUlistNotifier extends AsyncNotifier<UserUlistState> {
  Future<void> _pendingOperation = Future<void>.value();

  Future<T?> _serializeOperation<T>(Future<T> Function() operation) {
    final session = _currentSession;
    final result = _pendingOperation.then<T?>((_) async {
      if (!ref.mounted) {
        return null;
      }

      await future;

      if (!_isCurrentSession(session)) {
        return null;
      }

      return operation();
    });

    // Refreshes and optimistic writes share a queue to keep their snapshots consistent.
    _pendingOperation = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return result;
  }

  ({String? id, String? token}) get _currentSession {
    final auth = ref.read(authProvider).value;

    return (id: auth?.userId, token: auth?.token);
  }

  bool _isCurrentSession(({String? id, String? token}) session) {
    return ref.mounted && _currentSession == session;
  }

  @override
  Future<UserUlistState> build() async {
    final auth = await ref.watch(authProvider.future);

    if (!auth.isAuthenticated || !ref.mounted) {
      return const UserUlistState();
    }

    final session = (id: auth.userId, token: auth.token);
    final cachedEntries = _readCachedEntries();

    if (cachedEntries.isEmpty) {
      return _syncUserList(session, fallbackEntries: cachedEntries);
    }

    // Hydrate the library before its refresh, which uses the regular write queue.
    Future<void>(() async {
      if (_isCurrentSession(session)) {
        try {
          await syncUserListAndData(showLoading: false);
        } catch (_) {
          // The sync state retains the cached entries and records the error.
        }
      }
    });

    return UserUlistState(
      entries: cachedEntries,
      lastSyncedAt: _lastSync(session.id!),
    );
  }

  DateTime? _lastSync(String userId) =>
      AppStorage.mainBox.get('library_last_sync_$userId') as DateTime?;

  Map<String, VnUlistEntry> _readCachedEntries() {
    try {
      return {
        for (final entry in AppStorage.libraryBox.values) entry.id: entry,
      };
    } catch (error, stackTrace) {
      developer.log(
        'Failed to read cached user list.',
        name: 'UserUlistNotifier',
        error: error,
        stackTrace: stackTrace,
      );

      return const {};
    }
  }

  Future<void> syncUserListAndData({bool showLoading = true}) async {
    final refreshed = await _serializeOperation(() async {
      final session = _currentSession;

      if (session.id == null) {
        return const UserUlistState();
      }

      if (showLoading) {
        state = AsyncData(
          state.requireValue.copyWith(
            isLoading: true,
            syncErrorMessage: () => null,
          ),
        );
      }

      final result = await _syncUserList(
        session,
        fallbackEntries: state.requireValue.entries,
      );

      if (_isCurrentSession(session)) {
        state = AsyncData(result);
      }

      return result;
    });
    final errorMessage = refreshed?.syncErrorMessage;

    if (errorMessage != null) {
      throw Exception(errorMessage);
    }
  }

  Future<UserUlistState> _syncUserList(
    ({String? id, String? token}) session, {
    Map<String, VnUlistEntry>? fallbackEntries,
  }) async {
    if (!_isCurrentSession(session)) {
      return const UserUlistState();
    }

    final cachedEntries = fallbackEntries ?? _readCachedEntries();
    final repository = ref.read(vnRepositoryProvider);
    final entries = <String, VnUlistEntry>{};

    try {
      final labels = await repository.getUserListLabels();

      var page = 1;
      var hasMore = true;

      while (hasMore && _isCurrentSession(session)) {
        final data = await repository.getUserList(
          user: session.id!,
          page: page,
        );
        final results = data['results'];

        if (results is! List || data['more'] is! bool) {
          throw const FormatException('Incomplete VNDB list response.');
        }

        for (final item in results) {
          final entry = VnUlistEntry.fromJson(item as Map<String, dynamic>);

          entries[entry.id] = entry;
        }

        hasMore = data['more'] as bool;
        page++;
      }

      if (!_isCurrentSession(session)) {
        return const UserUlistState();
      }

      final labelsBox = AppStorage.labelsBox;
      final cachedLabels = {
        for (final label in labels) label.id.toString(): label,
      };
      final removedLabels = labelsBox.keys
          .where(
            (key) => !cachedLabels.containsKey(key),
          )
          .toList();

      await labelsBox.putAll(cachedLabels);

      if (!_isCurrentSession(session)) {
        return const UserUlistState();
      }

      await labelsBox.deleteAll(removedLabels);

      if (!_isCurrentSession(session)) {
        return const UserUlistState();
      }

      ref.invalidate(ulistLabelsProvider);
      await _saveEntriesToCache(entries, session);

      return _isCurrentSession(session)
          ? UserUlistState(
              entries: entries,
              lastSyncedAt: _lastSync(session.id!),
            )
          : const UserUlistState();
    } catch (error) {
      if (!_isCurrentSession(session)) {
        return const UserUlistState();
      }

      return UserUlistState(
        entries: cachedEntries,
        lastSyncedAt: _lastSync(session.id!),
        syncErrorMessage: cleanErrorMessage(error),
      );
    }
  }

  Future<void> _saveEntriesToCache(
    Map<String, VnUlistEntry> entries,
    ({String? id, String? token}) session,
  ) async {
    try {
      final box = AppStorage.libraryBox;
      final removedKeys = box.keys
          .where(
            (key) => !entries.containsKey(key),
          )
          .toList();

      await box.putAll({
        for (final entry in entries.entries)
          if (box.get(entry.key) != entry.value) entry.key: entry.value,
      });

      if (_isCurrentSession(session)) {
        await box.deleteAll(removedKeys);
      }

      if (_isCurrentSession(session)) {
        await AppStorage.mainBox.put(
          'library_last_sync_${session.id}',
          DateTime.now(),
        );
      }
    } catch (error, stackTrace) {
      _logCacheWriteError(error, stackTrace);
    }
  }

  Future<bool> updateVote(VisualNovel vn, int? voteScore) {
    return _updateEntry(
      vn.id,
      change: (entry) => entry.copyWith(vote: voteScore, vn: vn),
      save: (repository) => repository.updateUserListEntry(
        vnId: vn.id,
        vote: voteScore,
        updateVote: true,
      ),
    );
  }

  Future<bool> updateLabels(
    String vnId,
    List<int> labels, {
    VisualNovel? vn,
  }) {
    // Capture the edit before it queues behind a refresh or another write.
    final original = state.value?.entries[vnId]?.labels.toSet() ?? <int>{};
    final requested = labels.toSet()..removeAll({0, 7});
    final added = requested.difference(original);
    final removed = original.difference(requested);

    if (requested.where(readingStatusIds.contains).length > 1) {
      return Future.value(false);
    }

    if (added.any(readingStatusIds.contains)) {
      removed.addAll(readingStatusIds.difference(requested));
    }

    if (added.isEmpty && removed.isEmpty) {
      return Future.value(true);
    }

    return _updateEntry(
      vnId,
      change: (entry) => entry.copyWith(
        labels: ({...entry.labels, ...added}..removeAll(removed)).toList()
          ..sort(),
        vn: vn ?? entry.vn,
      ),
      save: (repository) => repository.updateUserListEntry(
        vnId: vnId,
        labelsToAdd: added.toList(),
        labelsToRemove: removed.toList(),
      ),
    );
  }

  Future<bool> _updateEntry(
    String vnId, {
    required VnUlistEntry Function(VnUlistEntry entry) change,
    required Future<void> Function(VnRepository repository) save,
  }) async {
    final saved = await _serializeOperation(() async {
      if (ref.read(authProvider).value?.canWriteList != true) {
        return false;
      }

      final session = _currentSession;
      final repository = ref.read(vnRepositoryProvider);
      final currentState = state.requireValue;
      final currentEntry =
          currentState.entries[vnId] ??
          VnUlistEntry(id: vnId, added: _currentUnixTimestamp());
      final entry = change(currentEntry);

      state = AsyncData(
        currentState.copyWith(
          entries: {...currentState.entries, vnId: entry},
          errorMessage: () => null,
        ),
      );

      try {
        await save(repository);
      } catch (error) {
        if (_isCurrentSession(session)) {
          state = AsyncData(
            currentState.copyWith(errorMessage: () => cleanErrorMessage(error)),
          );
        }

        return false;
      }

      if (!_isCurrentSession(session)) {
        return false;
      }

      try {
        await AppStorage.libraryBox.put(vnId, entry);
      } catch (error, stackTrace) {
        _logCacheWriteError(error, stackTrace);
      }

      return _isCurrentSession(session);
    });

    return saved ?? false;
  }

  void _logCacheWriteError(Object error, StackTrace stackTrace) {
    developer.log(
      'Failed to save user list cache.',
      name: 'UserUlistNotifier',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

final userUlistProvider =
    AsyncNotifierProvider<UserUlistNotifier, UserUlistState>(
      UserUlistNotifier.new,
    );

final vnUlistProvider = Provider.autoDispose.family<VnUlistState, String>((
  ref,
  vnId,
) {
  final userListAsync = ref.watch(userUlistProvider);

  return userListAsync.when(
    data: (state) => VnUlistState(
      entry: state.entries[vnId],
      isLoading: state.isLoading,
      errorMessage: state.errorMessage,
    ),
    loading: () => const VnUlistState(isLoading: true),
    error: (error, stackTrace) => VnUlistState(
      errorMessage: cleanErrorMessage(error),
    ),
  );
});

final userUlistIsLoadingProvider = Provider.autoDispose<bool>((ref) {
  final userListAsync = ref.watch(userUlistProvider);

  return userListAsync.when(
    data: (state) => state.isLoading,
    loading: () => true,
    error: (error, stackTrace) => false,
  );
});

final libraryVnsByLabelProvider = Provider.autoDispose
    .family<List<VisualNovel>, int>((ref, labelId) {
      return ref.watch(
        _libraryVnIndexProvider.select((index) => index[labelId] ?? const []),
      );
    });

final _libraryVnIndexProvider =
    Provider.autoDispose<Map<int, List<VisualNovel>>>(
      (ref) {
        final entries = ref.watch(
          userUlistProvider.select((list) => list.value?.entries),
        );

        if (entries == null || entries.isEmpty) {
          return const {};
        }

        final sort = ref.watch(librarySortProvider);
        final titles = sort.field == 'title'
            ? ref.watch(titlePreferenceProvider)
            : null;
        final sorted = entries.values
            .where((entry) => entry.vn != null)
            .toList();
        final index = <int, List<VisualNovel>>{};

        sortLibraryEntries(sorted, sort, titles);

        for (final entry in sorted) {
          // VNDB derives the read-only Voted label from the vote itself.
          for (final labelId in {...entry.labels, if (entry.vote != null) 7}) {
            (index[labelId] ??= []).add(entry.vn!);
          }
        }

        return index;
      },
    );

int _currentUnixTimestamp() {
  return DateTime.now().millisecondsSinceEpoch ~/
      Duration.millisecondsPerSecond;
}

final libraryVnCountByLabelProvider = Provider.autoDispose.family<int, int>((
  ref,
  labelId,
) {
  return ref.watch(
    _libraryVnIndexProvider.select((index) => index[labelId]?.length ?? 0),
  );
});

final ulistLabelsProvider = Provider.autoDispose<List<VndbLabel>>((ref) {
  try {
    final box = AppStorage.labelsBox;

    return box.values.toList();
  } catch (error, stackTrace) {
    developer.log(
      'Failed to read cached ulist labels.',
      name: 'ulistLabelsProvider',
      error: error,
      stackTrace: stackTrace,
    );
  }

  return const [];
});
