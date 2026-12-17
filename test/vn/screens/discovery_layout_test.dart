import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/api/network_notice_provider.dart';
import 'package:visual_novel_observatory/vn/models/vn_release.dart';
import 'package:visual_novel_observatory/vn/providers/vn_releases_providers.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_cast_section.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_releases_section.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/vn_character.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/vn_character_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/core/widgets/app_bottom_sheet.dart';
import 'package:visual_novel_observatory/core/widgets/app_pagination.dart';
import 'package:visual_novel_observatory/vn/providers/search_category_providers.dart';
import 'package:visual_novel_observatory/vn/screens/search/search_screen.dart';
import 'package:visual_novel_observatory/vn/screens/vn_character/widgets/character_detail_content.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/character_preview_card.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_quotes_section.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/characters_section.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('failed cast and releases wait for their own Retry buttons', (
    tester,
  ) async {
    final offline = DioException.connectionError(
      requestOptions: RequestOptions(path: '/kana'),
      reason: 'Offline',
    );
    var castRequests = 0;
    var releaseRequests = 0;

    await tester.pumpWidget(
      ProviderScope(
        retry: retryVndbProvider,
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
          novelCastProvider.overrideWith((ref, id) async {
            if (++castRequests == 1) throw offline;

            return const [VnCharacter(id: 'c1', name: 'Coco')];
          }),
          vnReleasesProvider.overrideWith((ref, id) async {
            if (++releaseRequests == 1) throw offline;

            return const [VnRelease(id: 'r1', title: 'Original edition')];
          }),
        ],
        child: testMaterialApp(
          const Column(
            children: [
              VnCastSection(vnId: 'v17'),
              VnReleasesSection(vnId: 'v17'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 15));

    expect(find.text('Could not load characters.'), findsOneWidget);
    expect(find.text('Could not load releases.'), findsOneWidget);
    expect(find.text('Retry'), findsNWidgets(2));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(castRequests, 1);
    expect(releaseRequests, 1);

    await tester.tap(find.text('Retry').first);
    await tester.pumpAndSettle();

    expect(find.text('Coco'), findsOneWidget);
    expect(find.text('Could not load releases.'), findsOneWidget);
    expect(castRequests, 2);
    expect(releaseRequests, 1);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('1 release'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(releaseRequests, 2);
  });

  testWidgets('cast scrolls edge to edge and keeps roles aligned', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
        ],
        child: testMaterialApp(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.7),
              ),
              child: const CharactersSection(
                vnId: 'v17',
                characters: [
                  VnCharacter(
                    id: 'c1',
                    name: 'Coco',
                    vns: [VnCharacterVn(id: 'v17', role: 'main')],
                  ),
                  VnCharacter(
                    id: 'c2',
                    name: 'A character with a particularly long name',
                    vns: [VnCharacterVn(id: 'v17', role: 'side')],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.getTopLeft(find.byType(ListView)).dx, 0);
    expect(tester.getTopLeft(find.byType(CharacterPreviewCard).first).dx, 20);
    expect(
      tester.getTopLeft(find.text('Main character')).dy,
      tester.getTopLeft(find.text('Side character')).dy,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('quotes load in a sheet and a fast swipe dismisses it', (
    tester,
  ) async {
    var requests = 0;

    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.resetPadding);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(
              SettingsState(disableExplicitContent: false),
            ),
          ),
          novelQuotesProvider.overrideWith((ref, request) async {
            requests++;

            return (
              entries: [
                VnQuote(
                  id: 'q${request.$2}',
                  quote: request.$2 == 1 ? 'An example quote' : 'Second page',
                  score: 2,
                ),
              ],
              hasMore: request.$2 == 1,
            );
          }),
        ],
        child: testMaterialApp(
          const Column(
            children: [
              VnQuotesSection(vnId: 'v17'),
              Text('Details below quotes'),
            ],
          ),
        ),
      ),
    );

    expect(requests, 0);
    expect(find.text('An example quote'), findsNothing);

    await tester.tap(find.text('Quotes'));
    await tester.pumpAndSettle();

    expect(requests, 1);
    expect(find.text('An example quote'), findsOneWidget);
    expect(find.text('Details below quotes'), findsOneWidget);

    expect(find.byType(AppListSheet), findsOneWidget);
    expect(find.byType(AppPagination), findsOneWidget);
    expect(find.text('Page 1'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.byType(ListView)).dy,
      tester.getBottomLeft(find.byType(AppListSheet)).dy,
    );
    expect(
      tester.widget<AppPagination>(find.byType(AppPagination)).onPrevious,
      isNull,
    );

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2'), findsOneWidget);
    expect(find.text('Second page'), findsOneWidget);
    expect(
      tester.widget<AppPagination>(find.byType(AppPagination)).onNext,
      isNull,
    );

    await tester.tap(find.byTooltip('Previous page'));
    await tester.pumpAndSettle();
    expect(find.text('An example quote'), findsOneWidget);

    await tester.fling(find.text('Quotes').last, const Offset(0, 340), 2200);
    await tester.pumpAndSettle();

    expect(find.byType(AppListSheet), findsNothing);
    expect(find.text('An example quote'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expanded character traits stay open when scrolling back', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
          vnCharacterProvider.overrideWith(
            (_, _) async => VnCharacter(
              id: 'c1',
              name: 'Coco',
              traits: [
                for (var index = 0; index < 65; index++)
                  VnCharacterTrait(
                    id: 'i$index',
                    name: 'Character trait $index',
                    spoiler: 0,
                  ),
              ],
            ),
          ),
          visibleCharacterAppearancesProvider.overrideWith(
            (ref, request) async => [
              for (var index = 1; index <= 30; index++)
                VnCharacterVn(id: 'v$index', title: 'Novel $index'),
            ],
          ),
        ],
        child: testMaterialApp(
          const CharacterDetailContent(
            preview: VnCharacter(id: 'c1', name: 'Coco'),
            staff: null,
            vnId: null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('59 more'));
    await tester.pumpAndSettle();

    final scroll = find.byType(Scrollable);
    final position = tester.state<ScrollableState>(scroll).position;
    final bottom = position.maxScrollExtent;

    position.jumpTo(bottom);
    await tester.pumpAndSettle();
    await tester.drag(scroll, const Offset(0, 180));
    await tester.pumpAndSettle();

    expect(position.pixels, lessThan(bottom));
    expect(position.maxScrollExtent, closeTo(bottom, 1));

    position.jumpTo(0);
    await tester.pumpAndSettle();

    expect(find.text('59 more'), findsNothing);
    expect(find.text('Show less'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search options change the input hint and recent items', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
          catalogSearchRecentsProvider.overrideWith2(TestCatalogRecents.new),
          catalogDirectoryProvider.overrideWith((ref, request) async {
            return (
              entries: [
                CatalogEntry(id: 'c1', name: '${request.kind.label} match'),
              ],
              nextPage: null,
            );
          }),
        ],
        child: const MaterialApp(home: SearchScreen()),
      ),
    );

    await tester.tap(find.byTooltip('Search settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Characters'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byType(TextField)).decoration?.hintText,
      'Search for characters',
    );
    expect(find.text('Recent Characters'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Coco');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Characters match'), findsOneWidget);
    expect(find.text('Recent Characters'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Recent Characters'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class TestCatalogRecents extends CatalogSearchRecents {
  TestCatalogRecents(super.kind);

  @override
  List<CatalogEntry> build() => [
    CatalogEntry(id: 'recent', name: 'Recent ${kind.label}'),
  ];
}
