import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visual_novel_observatory/core/api/vndb_client.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/providers/vn_core_providers.dart';
import 'package:visual_novel_observatory/vn/providers/home_tab_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_list_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_search_providers.dart';
import 'package:visual_novel_observatory/vn/repository/vn_repository.dart';

import '../../helpers/test_harness.dart';

void main() {
  test(
    'changing filters discards an older search page still in flight',
    () async {
      final repository = ControlledCatalogRepository();
      final container = ProviderContainer.test(
        overrides: [
          publicVnRepositoryProvider.overrideWithValue(repository),
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
        ],
      );
      final filters = container.read(searchFiltersProvider.notifier);

      container.listen(vnSearchProvider, (_, _) {});
      filters.apply((
        filters: defaultSearchFilters.filters.copyWith(lang: ['en']),
        sort: defaultSearchFilters.sort,
      ));
      await pumpEventQueue();
      repository.pending.single.complete({
        'vns': [const VisualNovel(id: 'v1', title: 'First match')],
        'hasMore': true,
      });
      await container.pump();

      final pendingPage = container.read(vnSearchProvider.notifier).fetchVns();

      filters.apply((
        filters: defaultSearchFilters.filters.copyWith(lang: ['ja']),
        sort: defaultSearchFilters.sort,
      ));
      await pumpEventQueue();
      expect(repository.pages, [1, 2, 1]);
      expect(repository.explicitFilters, everyElement(isTrue));
      repository.pending.last.complete({
        'vns': [const VisualNovel(id: 'v3', title: 'New match')],
        'hasMore': false,
      });
      await container.pump();
      repository.pending[1].complete({
        'vns': [const VisualNovel(id: 'v2', title: 'Stale match')],
        'hasMore': true,
      });
      await pendingPage;

      final result = container.read(vnSearchProvider);

      expect(result.vns.single.id, 'v3');
      expect(result.hasMore, isFalse);
    },
  );

  test('only active Home feeds refresh when query settings change', () async {
    final repository = ControlledCatalogRepository();
    final container = ProviderContainer.test(
      overrides: [
        publicVnRepositoryProvider.overrideWithValue(repository),
        settingsProvider.overrideWith(
          () => TestSettingsNotifier(SettingsState()),
        ),
        homeTabsProvider.overrideWith(ReviewHomeTabs.new),
      ],
    );
    final popular = homeVnListProvider(HomeTabIds.mostPopular);
    final recent = homeVnListProvider(HomeTabIds.recentlyReleased);
    final settings = container.read(settingsProvider.notifier);
    final subscription = container.listen(popular, (_, _) {});

    await container.pump();
    subscription.close();
    container.listen(recent, (_, _) {});
    await container.pump();
    settings.state = settings.state.copyWith(themeMode: 'dark');
    await container.pump();
    expect(repository.sorts, ['votecount', 'released']);

    settings.state = settings.state.copyWith(spoilerLevel: 1);
    await pumpEventQueue();
    expect(repository.sorts, ['votecount', 'released', 'released']);
    settings.state = settings.state.copyWith(disableExplicitContent: false);
    await pumpEventQueue();
    expect(repository.sorts.last, 'released');
    expect(repository.sorts.length, 4);

    final stale = repository.pending.removeAt(0);

    container.listen(popular, (_, _) {});
    await container.pump();
    expect(repository.sorts.length, 5);
    expect(repository.sorts.last, 'votecount');
    expect(repository.refreshes.last, isTrue);
    expect(repository.explicitFilters.last, isFalse);
    repository.pending.last.complete({
      'vns': [const VisualNovel(id: 'v2', title: 'Updated novel')],
      'hasMore': false,
    });
    await container.pump();
    stale.complete({
      'vns': [const VisualNovel(id: 'v1', title: 'Old novel')],
      'hasMore': true,
    });
    await container.pump();
    expect(container.read(popular).vns.single.id, 'v2');
  });

  test('upcoming pages use the same local day until refreshed', () async {
    const id = HomeTabIds.upcomingReleases;
    final provider = homeVnListProvider(id);
    final repository = ControlledCatalogRepository();
    var now = DateTime(2026, 12, 31, 23, 58);
    final container = ProviderContainer.test(
      overrides: [
        publicVnRepositoryProvider.overrideWithValue(repository),
        settingsProvider.overrideWith(
          () => TestSettingsNotifier(SettingsState()),
        ),
        homeTabsProvider.overrideWith(ReviewHomeTabs.new),
        provider.overrideWith(() => HomeVnListNotifier(id, now: () => now)),
      ],
    );
    final result = {
      'vns': [const VisualNovel(id: 'v1', title: 'Winter')],
      'hasMore': true,
    };

    container.listen(provider, (_, _) {});
    await container.pump();
    repository.pending.single.complete(result);
    await container.pump();
    now = DateTime(2027, 1, 1, 0, 1);
    final notifier = container.read(provider.notifier);
    final page = notifier.fetchVns();

    repository.pending.last.complete(result);
    await page;
    final refresh = notifier.refresh();

    repository.pending.last.complete({...result, 'isOfflineFallback': true});
    await refresh;
    final nextPage = notifier.fetchVns();

    repository.pending.last.complete(result);
    await nextPage;
    final online = notifier.refresh();

    repository.pending.last.complete(result);
    await online;
    expect(repository.pages, [1, 2, 1, 3, 1]);
    expect(repository.queries, [
      ['released', '>=', '2027-01-01'],
      ['released', '>=', '2027-01-01'],
      ['released', '>=', '2027-01-02'],
      ['released', '>=', '2027-01-01'],
      ['released', '>=', '2027-01-02'],
    ]);
    expect(repository.cacheKeys.first, isNot(repository.cacheKeys.last));
  });

  test('home pagination retries without discarding loaded novels', () async {
    final repository = ControlledCatalogRepository();
    final container = ProviderContainer.test(
      overrides: [
        publicVnRepositoryProvider.overrideWithValue(repository),
        settingsProvider.overrideWith(
          () => TestSettingsNotifier(SettingsState()),
        ),
        homeTabsProvider.overrideWith(ReviewHomeTabs.new),
      ],
    );
    final provider = homeVnListProvider(HomeTabIds.mostPopular);
    final subscription = container.listen(provider, (_, _) {});
    await container.pump();
    repository.pending.removeAt(0).complete({
      'vns': [const VisualNovel(id: 'v1', title: 'Novel')],
      'hasMore': true,
    });
    await container.pump();

    final notifier = container.read(provider.notifier);
    final nextPage = notifier.fetchVns();
    repository.pending.removeAt(0).completeError(Exception('Offline'));
    await nextPage;
    await notifier.fetchVns();
    expect(repository.pages, [1, 2]);
    expect(container.read(provider).vns.single.id, 'v1');

    final retry = notifier.retry();
    repository.pending.removeAt(0).complete({
      'vns': [const VisualNovel(id: 'v2', title: 'Another novel')],
      'hasMore': false,
    });
    await retry;
    expect(repository.pages, [1, 2, 2]);
    expect(container.read(provider).vns.map((vn) => vn.id), ['v1', 'v2']);
    expect(container.read(provider).errorMessage, isNull);

    subscription.close();
    await container.pump();
    container.listen(provider, (_, _) {});
    await container.pump();
    expect(repository.pages, [1, 2, 2]);
    expect(container.read(provider).vns.map((vn) => vn.id), ['v1', 'v2']);

    final refresh = notifier.refresh();
    expect(repository.pages, [1, 2, 2, 1]);
    expect(repository.refreshes.last, isTrue);
    expect(container.read(provider).vns.map((vn) => vn.id), ['v1', 'v2']);

    repository.pending.removeAt(0).complete({
      'vns': [const VisualNovel(id: 'v1', title: 'Novel')],
      'hasMore': true,
      'isOfflineFallback': true,
    });
    await refresh;
    expect(container.read(provider).vns.map((vn) => vn.id), ['v1', 'v2']);

    final failedRefresh = notifier.refresh();
    repository.pending.removeAt(0).completeError(Exception('Refresh failed'));
    await failedRefresh;
    expect(container.read(provider).vns.map((vn) => vn.id), ['v1', 'v2']);

    final retryRefresh = notifier.retry();
    expect(repository.pages, [1, 2, 2, 1, 1, 1]);
    expect(repository.refreshes.last, isTrue);
    repository.pending.removeAt(0).complete({
      'vns': [const VisualNovel(id: 'v3', title: 'Updated novel')],
      'hasMore': false,
    });
    await retryRefresh;
    expect(container.read(provider).vns.single.id, 'v3');
  });

  for (final isTag in [true, false]) {
    final name = isTag ? 'tag' : 'developer';
    final provider = isTag
        ? vnListByTagProvider('g1')
        : vnListByDeveloperProvider('p1');

    test(
      '$name feed stops retries after an error and retries the same page',
      () async {
        final repository = ControlledCatalogRepository();
        final container = ProviderContainer.test(
          overrides: [
            publicVnRepositoryProvider.overrideWithValue(repository),
            settingsProvider.overrideWith(
              () => TestSettingsNotifier(SettingsState()),
            ),
          ],
        );
        container.listen(provider, (_, _) {});
        await container.pump();
        repository.pending.removeAt(0).complete({
          'vns': [const VisualNovel(id: 'v1', title: 'Novel')],
          'hasMore': true,
        });
        await container.pump();

        Future<void> fetch() => isTag
            ? container.read(vnListByTagProvider('g1').notifier).fetchVns()
            : container
                  .read(vnListByDeveloperProvider('p1').notifier)
                  .fetchVns();

        final loadMore = fetch();
        repository.pending.removeAt(0).completeError(Exception('Offline'));
        await loadMore;
        await fetch();
        await fetch();

        expect(repository.pages, [1, 2]);
        expect(container.read(provider).vns.single.id, 'v1');
        expect(container.read(provider).isLoadMore, isFalse);

        final retry = isTag
            ? container.read(vnListByTagProvider('g1').notifier).retry()
            : container.read(vnListByDeveloperProvider('p1').notifier).retry();
        repository.pending.removeAt(0).complete({
          'vns': [const VisualNovel(id: 'v2', title: 'Another novel')],
          'hasMore': false,
        });
        await retry;

        expect(repository.pages, [1, 2, 2]);
        expect(container.read(provider).vns.map((vn) => vn.id), ['v1', 'v2']);
        expect(container.read(provider).errorMessage, isNull);
      },
    );

    test(
      '$name feed disposes after leaving and ignores late responses',
      () async {
        final repository = ControlledCatalogRepository();
        final container = ProviderContainer.test(
          overrides: [
            publicVnRepositoryProvider.overrideWithValue(repository),
            settingsProvider.overrideWith(
              () => TestSettingsNotifier(SettingsState()),
            ),
          ],
        );
        final subscription = container.listen(provider, (_, _) {});
        await container.pump();
        expect(repository.pages, [1]);

        subscription.close();
        await container.pump();
        expect(container.read(provider.exists), isFalse);

        repository.pending.removeAt(0).complete({
          'vns': <VisualNovel>[],
          'hasMore': false,
        });
        await container.pump();
        expect(container.read(provider.exists), isFalse);
      },
    );
  }
}

class ControlledCatalogRepository extends VnRepository {
  ControlledCatalogRepository() : super(VndbClient());

  final pages = <int>[];
  final queries = <List<dynamic>>[];
  final cacheKeys = <String?>[];
  final sorts = <String?>[];
  final explicitFilters = <bool>[];
  final refreshes = <bool>[];
  final pending = <Completer<Map<String, dynamic>>>[];

  Future<Map<String, dynamic>> _request(int page) {
    final result = Completer<Map<String, dynamic>>();

    pages.add(page);
    pending.add(result);
    return result.future;
  }

  @override
  Future<Map<String, dynamic>> getVisualNovels({
    required List<dynamic> filters,
    required int page,
    int resultsPerPage = 15,
    String? sort,
    bool reverse = true,
    bool disableExplicitContentFilter = false,
    String? cacheKey,
    bool refresh = false,
  }) {
    queries.add(filters);
    cacheKeys.add(cacheKey);
    sorts.add(sort);
    explicitFilters.add(disableExplicitContentFilter);
    refreshes.add(refresh);
    return _request(page);
  }

  @override
  Future<Map<String, dynamic>> getVisualNovelsByTag({
    required String tagId,
    required int spoilerLevel,
    required int page,
    int resultsPerPage = 15,
    bool disableExplicitContentFilter = false,
  }) => _request(page);

  @override
  Future<Map<String, dynamic>> getVisualNovelsByDeveloper({
    required String developerId,
    required int page,
    int resultsPerPage = 15,
    bool disableExplicitContentFilter = false,
  }) => _request(page);
}

class ReviewHomeTabs extends HomeTabsNotifier {
  @override
  HomeTabsState build() => const HomeTabsState(
    customTabs: [],
    selectedTabId: HomeTabIds.mostPopular,
  );
}
