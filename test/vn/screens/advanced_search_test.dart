import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/api/vndb_client.dart';
import 'package:visual_novel_observatory/core/utils/error_utils.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_tag.dart';
import 'package:visual_novel_observatory/vn/providers/search_category_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_providers.dart';
import 'package:visual_novel_observatory/vn/screens/search/search_screen.dart';

import '../../core/api/vndb_client_test.dart' show RecordingHttpClientAdapter;
import '../../helpers/test_harness.dart';

void main() {
  late ProviderContainer container;
  late RecordingHttpClientAdapter adapter;

  Future<void> openSearch(WidgetTester tester) async {
    adapter = RecordingHttpClientAdapter();
    final client = VndbClient(dio: Dio()..httpClientAdapter = adapter);

    addTearDown(client.close);
    container = ProviderContainer.test(
      overrides: [
        publicVndbClientProvider.overrideWithValue(client),
        settingsProvider.overrideWith(
          () => TestSettingsNotifier(
            SettingsState(disableExplicitContent: false),
          ),
        ),
        recentlyOpenedSearchProvider.overrideWithBuild(
          (_, _) => const [
            VisualNovel(id: 'v1', title: 'Recent novel'),
          ],
        ),
        catalogSearchRecentsProvider.overrideWithBuild((_, _) => const []),
      ],
    );
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SearchScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  void queueResult() {
    adapter.enqueueJson({
      'results': [
        {'id': 'v2', 'title': 'Matched novel'},
      ],
      'more': false,
    });
  }

  testWidgets(
    'filters alone search immediately, back cancels, reset restores recents',
    (tester) async {
      await openSearch(tester);
      final open = find.byTooltip('Advanced filters');
      final apply = find.text('Apply Filters');
      final complete = find.widgetWithText(ChoiceChip, 'Complete');

      expect(find.text('Recent novel'), findsOneWidget);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.text('Advanced Filters'), findsOneWidget);
      expect(find.text('Tab Name'), findsNothing);
      expect(find.text('0.0 / 10.0'), findsOneWidget);
      expect(find.text('0 votes'), findsOneWidget);
      await tester.ensureVisible(complete);
      await tester.pumpAndSettle();
      await tester.tap(complete);
      await tester.pumpAndSettle();
      expect(adapter.requests, isEmpty);

      queueResult();
      await tester.tap(apply);
      await tester.pumpAndSettle();
      final body = adapter.requests.single.data;

      expect(body['filters'], [
        'release',
        '=',
        ['rtype', '=', 'complete'],
      ]);
      expect(body['sort'], 'rating');
      expect(body['reverse'], isTrue);
      expect(find.text('Matched novel'), findsOneWidget);
      expect(find.text('Recent novel'), findsNothing);

      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(complete).selected, isTrue);
      await tester.tap(find.byTooltip('Reset'));
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(complete).selected, isFalse);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Matched novel'), findsOneWidget);

      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(complete).selected, isTrue);
      await tester.tap(find.byTooltip('Reset'));
      await tester.tap(apply);
      await tester.pumpAndSettle();
      expect(find.text('Recent novel'), findsOneWidget);
      expect(find.byTooltip('Clear filters'), findsNothing);
      expect(adapter.requests, hasLength(1));
    },
  );

  testWidgets(
    'title, filters and sort survive paging and clear independently',
    (tester) async {
      await openSearch(tester);
      queueResult();
      await tester.enterText(find.byType(TextField), ' Wi');
      await tester.pump(const Duration(milliseconds: 150));
      await tester.enterText(find.byType(TextField), ' Winter ');
      await tester.pumpAndSettle();
      final plain = adapter.requests.single.data;

      expect(plain['filters'], ['search', '=', 'Winter']);
      expect(plain['sort'], 'searchrank');
      expect(plain['reverse'], isFalse);

      await tester.tap(find.byTooltip('Advanced filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Votes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Votes'));
      await tester.ensureVisible(find.text('Finished'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finished'));
      await tester.pumpAndSettle();
      adapter.enqueueJson({
        'results': [
          for (var i = 1; i <= 8; i++) {'id': 'v$i', 'title': 'Winter $i'},
        ],
        'more': true,
      });
      await tester.tap(find.text('Apply Filters'));
      await tester.pumpAndSettle();
      final filtered = adapter.requests.last.data;

      expect(filtered['filters'], [
        'and',
        ['search', '=', 'Winter'],
        ['devstatus', '=', 0],
      ]);
      expect(filtered['sort'], 'votecount');
      expect(filtered['reverse'], isFalse);
      expect(filtered['page'], 1);
      adapter.enqueueJson({'results': [], 'more': false});
      await tester.drag(find.text('Winter 1'), const Offset(0, -460));
      await tester.pumpAndSettle();
      expect(adapter.requests.last.data, {...filtered as Map, 'page': 2});

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 480));
      await tester.pumpAndSettle();
      queueResult();
      await tester.tap(find.byTooltip('Clear filters'));
      await tester.pumpAndSettle();
      expect(adapter.requests.last.data, plain);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        ' Winter ',
      );
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Recent novel'), findsOneWidget);
      expect(adapter.requests, hasLength(4));
    },
  );

  testWidgets(
    'novel filters stay separate from other search categories and Home',
    (tester) async {
      await openSearch(tester);
      const filters = VnFilterState(
        lang: ['en'],
        platform: ['win', 'lin'],
        matchSameRelease: true,
        excludedTags: [VnTag(id: 'g23', name: 'Hidden', category: 'ero')],
        tags: [VnTag(id: 'g5', name: 'Drama', category: 'cont')],
      );
      const sort = VnSortState(field: 'title', descending: false);
      final settings = container.read(settingsProvider.notifier);

      settings.state = settings.state.copyWith(spoilerLevel: 1);
      queueResult();
      container.read(searchFiltersProvider.notifier).apply((
        filters: filters,
        sort: sort,
      ));
      await tester.pumpAndSettle();
      final body = adapter.requests.single.data;

      expect(
        body['filters'],
        filters.buildQuery(spoilerLevel: 1, hideSexualContent: true),
      );
      expect(body['filters'].toString(), isNot(contains('g23')));
      expect(body['sort'], 'title');
      expect(container.read(homeTabsProvider.exists), isFalse);

      container
          .read(searchCategoryProvider.notifier)
          .select(SearchCategory.characters);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Advanced filters'), findsNothing);
      expect(find.text('Matched novel'), findsNothing);
      expect(adapter.requests, hasLength(1));
      queueResult();
      container
          .read(searchCategoryProvider.notifier)
          .select(SearchCategory.novels);
      await tester.pumpAndSettle();
      expect(find.text('Matched novel'), findsOneWidget);
      expect(adapter.requests.last.data, body);

      settings.state = settings.state.copyWith(themeMode: 'dark');
      await tester.pumpAndSettle();
      expect(adapter.requests, hasLength(2));
      queueResult();
      settings.state = settings.state.copyWith(
        blurSexualContent: false,
        spoilerLevel: 2,
      );
      await tester.pumpAndSettle();
      expect(
        adapter.requests.last.data['filters'],
        contains(
          equals([
            'tag',
            '!=',
            ['g23', 2, 0],
          ]),
        ),
      );
    },
  );

  testWidgets('filters apply even when title results arrive in the editor', (
    tester,
  ) async {
    await openSearch(tester);
    queueResult();
    await tester.enterText(find.byType(TextField), 'Winter');
    await tester.pump();
    await tester.tap(find.byTooltip('Advanced filters'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(adapter.requests, hasLength(1));

    await tester.ensureVisible(find.text('Complete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete'));
    await tester.pumpAndSettle();
    queueResult();
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();
    expect(adapter.requests, hasLength(2));
    expect(adapter.requests.last.data['sort'], 'searchrank');

    queueResult();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(adapter.requests.last.data['sort'], 'rating');
    expect(adapter.requests.last.data['filters'], [
      'release',
      '=',
      ['rtype', '=', 'complete'],
    ]);
    expect(find.text('Matched novel'), findsOneWidget);
  });

  testWidgets('offline filtered searches never substitute unrelated recents', (
    tester,
  ) async {
    await openSearch(tester);
    adapter.failConnection = true;
    container.read(searchFiltersProvider.notifier).apply((
      filters: defaultSearchFilters.filters.copyWith(lang: ['en']),
      sort: VnSortState.relevance,
    ));
    await tester.pumpAndSettle();
    expect(find.text(vndbConnectionMessage), findsOneWidget);
    expect(find.text('Recent novel'), findsNothing);
    adapter.failConnection = false;
    queueResult();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Matched novel'), findsOneWidget);
    expect(adapter.requests.last.data, adapter.requests.first.data);
  });
}
