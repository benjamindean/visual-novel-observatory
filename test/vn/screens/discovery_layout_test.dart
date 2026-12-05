import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/vn_character.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/core/widgets/app_bottom_sheet.dart';
import 'package:visual_novel_observatory/vn/providers/search_category_providers.dart';
import 'package:visual_novel_observatory/vn/screens/search/search_screen.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/character_preview_card.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_quotes_section.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/characters_section.dart';

import '../../helpers/test_harness.dart';

void main() {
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
              entries: const [
                VnQuote(id: 'q1', quote: 'An example quote', score: 2),
              ],
              hasMore: false,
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
    await tester.fling(find.text('Quotes').last, const Offset(0, 340), 2200);
    await tester.pumpAndSettle();

    expect(find.byType(AppListSheet), findsNothing);
    expect(find.text('An example quote'), findsNothing);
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
