import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:visual_novel_observatory/core/api/vndb_client.dart';
import 'package:visual_novel_observatory/core/storage/app_storage.dart';
import 'package:visual_novel_observatory/vn/providers/vn_core_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_tags_providers.dart';
import 'package:visual_novel_observatory/vn/repository/vn_repository.dart';

void main() {
  late Directory directory;
  late ProviderContainer container;
  late PendingTagsRepository repository;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('observatory_tag_tests_');
    Hive.init(directory.path);
    await AppStorage.init();
  });
  tearDownAll(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });
  setUp(() async {
    await AppStorage.mainBox.put('vndb_tags_cache', '[]');
    final client = VndbClient();
    addTearDown(client.close);
    repository = PendingTagsRepository(client);
    container = ProviderContainer(
      overrides: [publicVnRepositoryProvider.overrideWithValue(repository)],
    );
  });
  tearDown(() {
    container.dispose();
  });

  test('repeated tag reloads do not start another download', () async {
    final notifier = container.read(localTagsProvider.notifier);
    final pending = notifier.fetchAndCacheAllTags();

    await notifier.fetchAndCacheAllTags();
    expect(repository.pages, [1]);
    repository.result.complete({
      'results': [
        {'id': 'g1', 'name': 'A tag'},
      ],
      'more': false,
    });
    await pending;
    expect(container.read(localTagsProvider).tags.single.name, 'A tag');
    expect(container.read(localTagsProvider).isLoading, isFalse);
  });

  test('disposed tag providers ignore responses and stop pagination', () async {
    final pending = container
        .read(localTagsProvider.notifier)
        .fetchAndCacheAllTags();

    container.dispose();
    repository.result.complete({
      'results': [
        {'id': 'g1', 'name': 'A tag'},
      ],
      'more': true,
    });
    await pending;
    expect(repository.pages, [1]);
    expect(AppStorage.mainBox.get('vndb_tags_cache'), '[]');
  });
}

class PendingTagsRepository extends VnRepository {
  PendingTagsRepository(super.client);

  final pages = <int>[];
  final result = Completer<Map<String, dynamic>>();

  @override
  Future<Map<String, dynamic>> getTagsPage({
    int page = 1,
    int resultsPerPage = 100,
  }) {
    pages.add(page);

    return result.future;
  }
}
