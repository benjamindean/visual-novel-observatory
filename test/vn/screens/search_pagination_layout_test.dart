import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/app_pagination.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/search_category_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_search_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/vn/screens/catalog/catalog_directory_screen.dart';
import 'package:visual_novel_observatory/vn/screens/search/search_screen.dart';
import 'package:visual_novel_observatory/vn/widgets/app_search_input.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('voiced character search stays anchored when filtering a page', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWithBuild((_, _) => SettingsState()),
          catalogDirectoryProvider.overrideWith(
            (_, request) async {
              final name = request.query.isEmpty ? 'Character' : request.query;

              return (
                entries: [
                  for (var i = 1; i <= 20; i++)
                    CatalogEntry(id: 'c$i', name: '$name $i'),
                ],
                nextPage: request.query.isEmpty && request.page == 1 ? 2 : null,
              );
            },
          ),
        ],
        child: MaterialApp(
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            child: const CatalogDirectoryScreen(
              target: (title: 'Actor', staffId: 's1', traitId: null),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final input = find.byType(TextField);
    final list = find.byType(CustomScrollView);

    expect(tester.getBottomLeft(list).dy, 800);
    expect(tester.getBottomLeft(input).dy, 792);
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2'), findsOneWidget);
    await tester.tap(input);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    final field = tester.getRect(input);

    expect(field.bottom, 492);
    expect(
      tester.getBottomLeft(find.byType(AppPagination)).dy,
      lessThan(field.top),
    );
    await tester.enterText(input, '  Alex  ');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Alex 1'), findsOneWidget);
    expect(find.byType(AppPagination), findsNothing);
    await tester.drag(list, const Offset(0, -2500));
    await tester.pumpAndSettle();
    expect(tester.getRect(input), field);
    expect(
      tester.getBottomLeft(find.widgetWithText(ListTile, 'Alex 20')).dy,
      lessThan(field.top),
    );
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Page 1'), findsOneWidget);
    expect(tester.getRect(input), field);

    tester.view.physicalSize = const Size(844, 390);
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    await tester.pumpAndSettle();
    expect(find.byType(AppPagination), findsNothing);
    expect(
      tester.getBottomLeft(find.widgetWithText(ListTile, 'Character 1')).dy,
      lessThan(tester.getTopLeft(input).dy),
    );
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('Voiced characters'), findsOneWidget);
    expect(find.text('Page 1'), findsOneWidget);
    expect(tester.getBottomLeft(input).dy, 390 - 8);
  });

  testWidgets('catalog pager stays above the search input with the keyboard', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final container = ProviderContainer.test(
      overrides: [
        settingsProvider.overrideWith(
          () => TestSettingsNotifier(SettingsState()),
        ),
        catalogDirectoryProvider.overrideWith(
          (ref, request) async => (
            entries: const [CatalogEntry(id: 's1', name: 'Someone')],
            nextPage: request.page == 1 ? 2 : null,
          ),
        ),
      ],
    );
    container
        .read(searchCategoryProvider.notifier)
        .select(SearchCategory.staff);
    container.read(searchScreenQueryProvider.notifier).update('Someone');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SearchScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    for (final keyboardHeight in [0.0, 300.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboardHeight);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.byType(AppPagination)).dy,
        lessThan(tester.getTopLeft(find.byType(AppSearchInput)).dy),
      );
    }

    tester.view.physicalSize = const Size(844, 390);
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    await tester.pumpAndSettle();
    expect(find.byType(AppPagination), findsNothing);
    expect(
      tester.getBottomLeft(find.byType(ListTile)).dy,
      lessThan(tester.getTopLeft(find.byType(AppSearchInput)).dy),
    );
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
