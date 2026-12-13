import 'dart:io';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:visual_novel_observatory/auth/providers/auth_provider.dart';
import 'package:visual_novel_observatory/core/api/vndb_client.dart';
import 'package:visual_novel_observatory/core/storage/app_storage.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_ulist_entry.dart';
import 'package:visual_novel_observatory/vn/models/vndb_label.dart';
import 'package:visual_novel_observatory/vn/providers/library_tab_order_provider.dart';
import 'package:visual_novel_observatory/vn/providers/vn_core_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_ulist_providers.dart';
import 'package:visual_novel_observatory/vn/repository/vn_repository.dart';

import 'vn_ulist_providers_test.dart' show TestUserUlistNotifier;

const vn = VisualNovel(id: 'v17', title: 'Ever17');
const original = VnUlistEntry(
  id: 'v17',
  added: 100,
  vote: 85,
  labels: [1, 10],
  vn: vn,
);

void main() {
  late Directory directory;
  late ProviderContainer container;
  late RecordingListRepository repository;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('library_mutations_');
    Hive.init(directory.path);
    await AppStorage.init();
  });

  setUp(() async {
    await AppStorage.libraryBox.clear();
    await AppStorage.libraryBox.put(vn.id, original);
    repository = RecordingListRepository();
    container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(_LibraryAuthNotifier.new),
        userUlistProvider.overrideWith(
          () => TestUserUlistNotifier(
            const UserUlistState(entries: {'v17': original}),
          ),
        ),
        vnRepositoryProvider.overrideWithValue(repository),
      ],
    );
    await container.read(authProvider.future);
    await container.read(userUlistProvider.future);
  });

  tearDown(() => container.dispose());

  tearDownAll(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test(
    'saving tab order from Settings keeps the selected Library label',
    () async {
      final order = libraryTabOrderProvider('u1');
      final subscription = container.listen(order, (_, _) {});
      final notifier = container.read(order.notifier);

      await notifier.save([1, 2, 3], 2);
      await notifier.save([3, 1, 2]);
      expect(container.read(order), [3, 1, 2]);
      expect(AppStorage.mainBox.get('settings_last_library_label_id'), 2);
      subscription.close();
    },
  );

  test(
    'vote save and restore preserve labels, timestamp, and cached metadata',
    () async {
      final notifier = container.read(userUlistProvider.notifier);
      final saved = await notifier.updateVote(vn, null);
      final updated = container.read(userUlistProvider).value!.entries['v17']!;

      expect(saved, isTrue);
      expect(updated.vote, isNull);
      expect(updated.labels, [1, 10]);
      expect(updated.added, 100);
      expect(AppStorage.libraryBox.get('v17'), updated);
      expect(repository.requests.last, {'vnId': 'v17', 'vote': null});
      expect(await notifier.updateVote(vn, original.vote), isTrue);
      expect(AppStorage.libraryBox.get('v17'), original);
    },
  );

  test('label save and restore preserve exact decimal vote', () async {
    final notifier = container.read(userUlistProvider.notifier);
    final saved = await notifier.updateLabels('v17', [2, 10], vn: vn);
    final updated = container.read(userUlistProvider).value!.entries['v17']!;

    expect(saved, isTrue);
    expect(updated.labels, [2, 10]);
    expect(updated.vote, 85);
    expect(repository.requests.last, {
      'vnId': 'v17',
      'labels': [2, 10],
    });
    expect(await notifier.updateLabels('v17', original.labels, vn: vn), isTrue);
    expect(AppStorage.libraryBox.get('v17'), original);
  });

  test(
    'failed vote reports false and restores state and persisted cache',
    () async {
      repository.shouldFail = true;

      expect(
        await container.read(userUlistProvider.notifier).updateVote(vn, 90),
        isFalse,
      );
      expect(container.read(userUlistProvider).value!.entries['v17'], original);
      expect(AppStorage.libraryBox.get('v17'), original);
      expect(container.read(userUlistProvider).value!.errorMessage, isNotNull);
    },
  );

  test(
    'failed labels report false and restore state and persisted cache',
    () async {
      repository.shouldFail = true;

      expect(
        await container.read(userUlistProvider.notifier).updateLabels('v17', [
          2,
        ]),
        isFalse,
      );
      expect(container.read(userUlistProvider).value!.entries['v17'], original);
      expect(AppStorage.libraryBox.get('v17'), original);
    },
  );
  test(
    'queued edits survive an earlier failure and clear the old error',
    () async {
      final notifier = container.read(userUlistProvider.notifier);

      repository.firstRequestGate = Completer<void>();
      repository.failFirst = true;
      final voteSave = notifier.updateVote(vn, 90);

      await repository.firstRequestStarted.future;
      final labelsSave = notifier.updateLabels('v17', [2, 10], vn: vn);

      await Future<void>.delayed(Duration.zero);
      expect(repository.requests, hasLength(1));
      repository.firstRequestGate!.complete();
      expect(await voteSave, isFalse);
      expect(await labelsSave, isTrue);
      final updated = container.read(userUlistProvider).value!;

      expect(updated.entries['v17']!.vote, 85);
      expect(updated.entries['v17']!.labels, [2, 10]);
      expect(updated.errorMessage, isNull);
      expect(AppStorage.libraryBox.get('v17'), updated.entries['v17']);
    },
  );

  test(
    'refresh finishes before saving an edit and keeps the library visible',
    () async {
      final notifier = container.read(userUlistProvider.notifier);
      final refreshGate = Completer<void>();

      repository.refreshGate = refreshGate;
      final refresh = notifier.syncUserListAndData();

      await repository.refreshStarted.future;
      final edit = notifier.updateVote(vn, 90);

      expect(
        container.read(userUlistProvider).requireValue.entries[vn.id],
        original,
      );
      expect(repository.requests, isEmpty);

      refreshGate.complete();
      await refresh;

      expect(await edit, isTrue);
      expect(
        container.read(userUlistProvider).requireValue.entries[vn.id]?.vote,
        90,
      );
      expect(AppStorage.libraryBox.get(vn.id)?.vote, 90);
    },
  );

  test(
    'opening the library restores the cache before attempted sync completes',
    () async {
      final slowRepository = RecordingListRepository()
        ..refreshGate = Completer<void>()
        ..shouldFailRefresh = true;
      final freshContainer = ProviderContainer(
        overrides: [
          authProvider.overrideWith(_LibraryAuthNotifier.new),
          vnRepositoryProvider.overrideWithValue(slowRepository),
        ],
      );
      addTearDown(freshContainer.dispose);

      final syncEnded = Completer<UserUlistState>();
      freshContainer.listen(userUlistProvider, (_, next) {
        final value = next.value;

        if (value?.syncErrorMessage != null && !syncEnded.isCompleted) {
          syncEnded.complete(value);
        }
      });

      final initial = await freshContainer
          .read(userUlistProvider.future)
          .timeout(const Duration(seconds: 2));
      expect(initial.entries[vn.id], original);

      await slowRepository.refreshStarted.future;
      slowRepository.refreshGate!.complete();

      final afterFailure = await syncEnded.future;
      expect(afterFailure.entries[vn.id], original);
      expect(afterFailure.syncErrorMessage, 'Simulated sync failure');
    },
  );

  test('failed refresh exposes the error and keeps the cached list', () async {
    repository.shouldFailRefresh = true;

    await expectLater(
      container.read(userUlistProvider.notifier).syncUserListAndData(),
      throwsException,
    );

    final state = container.read(userUlistProvider).requireValue;

    expect(state.entries[vn.id], original);
    expect(state.syncErrorMessage, 'Simulated sync failure');
  });
}

class RecordingListRepository extends VnRepository {
  RecordingListRepository() : super(VndbClient());

  bool shouldFail = false;
  bool shouldFailRefresh = false;
  bool failFirst = false;
  Completer<void>? refreshGate;
  final refreshStarted = Completer<void>();
  Completer<void>? firstRequestGate;
  final firstRequestStarted = Completer<void>();
  final requests = <Map<String, dynamic>>[];

  @override
  Future<List<VndbLabel>> getUserListLabels() async => const [];

  @override
  Future<Map<String, dynamic>> getUserList({
    required String user,
    required int page,
    int resultsPerPage = 100,
  }) async {
    refreshStarted.complete();
    await refreshGate?.future;

    if (shouldFailRefresh) {
      throw Exception('Simulated sync failure');
    }

    return {
      'results': [
        {...original.toJson(), 'vn': vn.toJson()},
      ],
      'more': false,
    };
  }

  @override
  Future<void> updateUserListEntry({
    required String vnId,
    int? vote,
    bool updateVote = false,
    List<int>? labels,
    bool updateLabels = false,
  }) async {
    final isFirst = requests.isEmpty;

    requests.add({
      'vnId': vnId,
      if (updateVote) 'vote': vote,
      if (updateLabels) 'labels': labels,
    });

    if (isFirst) {
      firstRequestStarted.complete();
      await firstRequestGate?.future;
    }

    if (shouldFail || (isFirst && failFirst)) {
      throw Exception('Simulated failure');
    }
  }
}

class _LibraryAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async => const AuthState(
    token: 'test-token',
    userId: 'u1',
    username: 'test-user',
    permissions: ['listwrite'],
  );
}
