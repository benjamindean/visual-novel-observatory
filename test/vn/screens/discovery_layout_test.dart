import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/vn_character.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/vn/screens/catalog/catalog_directory_screen.dart';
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

  testWidgets('quotes stay inline and load only when expanded', (tester) async {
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

    await tester.tap(find.text('Quotes'));
    await tester.pumpAndSettle();

    expect(find.text('An example quote'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('catalogue uses tabs to switch result categories', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogDirectoryProvider.overrideWith((ref, request) async {
            final label = request.kind.label;
            final isFirstCharacterPage =
                request.kind == CatalogKind.character && request.page == 1;

            return (
              entries: [
                CatalogEntry(
                  id: 'entry',
                  name: '$label result ${request.page}',
                ),
              ],
              nextPage: isFirstCharacterPage ? 4 : null,
            );
          }),
        ],
        child: const MaterialApp(home: CatalogDirectoryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.text('Characters result 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('Characters result 4'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous page'));
    await tester.pumpAndSettle();
    expect(find.text('Characters result 1'), findsOneWidget);

    await tester.tap(find.text('Staff'));
    await tester.pumpAndSettle();

    expect(find.text('Staff result 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
