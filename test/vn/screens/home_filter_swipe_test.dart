import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/manage_tabs_sheet.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/vn_tag.dart';
import 'package:visual_novel_observatory/vn/providers/home_tab_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_filter_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_tags_providers.dart';
import 'package:visual_novel_observatory/vn/screens/filter/filter_tags_tile.dart';
import 'package:visual_novel_observatory/vn/screens/home/home_create_filter_screen.dart';
import 'package:visual_novel_observatory/vn/screens/home/widgets/home_manage_tabs_sheet.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('a second tap while saving cannot create another tab', (
    tester,
  ) async {
    final tabs = SwipeTestHomeTabs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
          homeTabsProvider.overrideWith(() => tabs),
        ],
        child: const MaterialApp(home: HomeCreateFilterScreen()),
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'My tab');
    await tester.tap(find.text('Create Tab'));
    await tester.tap(find.text('Create Tab'));
    expect(tabs.creates, 1);
    tabs.createGate.complete();
    await tester.pumpAndSettle();
  });

  for (final editTags in [false, true]) {
    final action = editTags ? 'Editing visible tags' : 'Renaming a tab';

    testWidgets('$action preserves hidden inclusions and exclusions', (
      tester,
    ) async {
      final tabs = SwipeTestHomeTabs();
      const visible = VnTag(id: 'g3', name: 'Visible tag', category: 'cont');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsProvider.overrideWith(
              () => TestSettingsNotifier(SettingsState()),
            ),
            homeTabsProvider.overrideWith(() => tabs),
            localTagsProvider.overrideWithBuild(
              (_, _) => const LocalTagsState(tags: [visible, hidden, excluded]),
            ),
          ],
          child: const MaterialApp(
            home: HomeCreateFilterScreen(tabId: 'my_filter'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Select Tags...'), findsNWidgets(2));

      if (editTags) {
        final picker = find.byType(FilterTagsTile).first;

        await tester.ensureVisible(picker);
        await tester.pumpAndSettle();
        await tester.tap(picker);
        await tester.pumpAndSettle();
        expect(find.text(hidden.name), findsNothing);
        expect(find.text(excluded.name), findsNothing);
        await tester.tap(find.text(visible.name));
        await tester.tap(find.text('Save Tags'));
        await tester.pumpAndSettle();
        expect(find.text(visible.name), findsOneWidget);
        expect(find.text(hidden.name), findsNothing);
      } else {
        await tester.enterText(find.byType(TextField).first, 'Renamed');
      }

      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();
      final saved = tabs.saved!;

      expect(saved.tags, unorderedEquals([hidden, if (editTags) visible]));
      expect(saved.excludedTags, [excluded]);
      expect(
        saved.buildApiFilters(hideSexualContent: true),
        VnFilterState(tags: [if (editTags) visible]).buildApiFilters(),
      );
      expect(
        saved.buildApiFilters(),
        containsAll([
          [
            'tag',
            '=',
            [hidden.id, 0, 0],
          ],
          [
            'tag',
            '!=',
            [excluded.id, 0, 0],
          ],
        ]),
      );
    });
  }

  testWidgets('filter actions edit or ask before removing a saved filter', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
          homeTabsProvider.overrideWith(SwipeTestHomeTabs.new),
        ],
        child: testMaterialApp(
          Builder(
            builder: (context) => FilledButton(
              onPressed: () => ManageTabsSheet.show<String>(
                context,
                builder: (_) => const HomeManageTabsSheet(),
              ),
              child: const Text('Open order dialog'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open order dialog'));
    await tester.pumpAndSettle();

    final filter = find.text(longFilterName);

    expect(tester.widget<Text>(filter).overflow, TextOverflow.ellipsis);
    expect(find.byTooltip('Edit tab').hitTestable(), findsOneWidget);
    expect(find.byTooltip('Remove tab').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Edit tab'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Tab'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Manage Tabs'), findsOneWidget);

    await tester.drag(filter, const Offset(-160, 0));
    await tester.pumpAndSettle();
    expect(find.text('Remove tab?'), findsOneWidget);

    final confirmation = find.ancestor(
      of: find.text('Remove tab?'),
      matching: find.byType(AlertDialog),
    );
    await tester.tap(
      find.descendant(of: confirmation, matching: find.text('Cancel')),
    );
    await tester.pumpAndSettle();
    expect(filter, findsOneWidget);

    await tester.tap(find.byTooltip('Remove tab'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: confirmation, matching: find.text('Remove')),
    );
    await tester.pumpAndSettle();
    expect(filter, findsNothing);
    expect(find.text('Manage Tabs'), findsOneWidget);
  });

  testWidgets('the grip reorders rows in a scrollable sheet', (tester) async {
    List<int>? savedOrder;

    await tester.pumpWidget(
      testMaterialApp(
        Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              savedOrder = await ManageTabsSheet.show<int>(
                context,
                builder: (_) => ManageTabsSheet<int>(
                  tabs: {
                    for (var index = 0; index < 20; index++)
                      index: 'Tab $index',
                  },
                ),
              );
            },
            child: const Text('Open order dialog'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open order dialog'));
    await tester.pumpAndSettle();

    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      ),
    );

    expect(scroll.position.maxScrollExtent, greaterThan(0));
    final grip = find.byIcon(Icons.drag_indicator_rounded).hitTestable().first;
    final gesture = await tester.startGesture(tester.getCenter(grip));

    for (var step = 0; step < 13; step++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 16));
    }

    final dragged = find.text('Tab 0');
    final surfaces = tester.widgetList<Material>(
      find.ancestor(of: dragged, matching: find.byType(Material)),
    );

    expect(surfaces.first.borderRadius, BorderRadius.circular(16));
    expect(surfaces.any((material) => material.elevation > 0), isFalse);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(scroll.position.pixels, 0);
    expect(
      tester.getTopLeft(find.text('Tab 0')).dy,
      greaterThan(tester.getTopLeft(find.text('Tab 1')).dy),
    );

    await tester.drag(find.text('Tab 2'), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(scroll.position.pixels, greaterThan(0));

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(savedOrder!.first, 1);
  });
}

const longFilterName = 'My very long saved filter name that needs an ellipsis';
const hidden = VnTag(id: 'g1', name: 'Hidden tag', category: 'ero');
const excluded = VnTag(id: 'g2', name: 'Hidden exclusion', category: 'ero');

class SwipeTestHomeTabs extends HomeTabsNotifier {
  VnFilterState? saved;
  final createGate = Completer<void>();
  int creates = 0;

  @override
  Future<void> addCustomTab({
    required String name,
    required VnFilterState filters,
    required VnSortState sort,
  }) {
    creates++;

    return createGate.future;
  }

  @override
  HomeTabsState build() => const HomeTabsState(
    customTabs: [
      HomeTabDefinition(
        id: 'my_filter',
        title: longFilterName,
        filters: VnFilterState(tags: [hidden], excludedTags: [excluded]),
        sort: VnSortState(field: 'rating'),
        isCustom: true,
      ),
    ],
    selectedTabId: HomeTabIds.mostPopular,
  );

  @override
  Future<void> updateCustomTab({
    required String tabId,
    required String name,
    required VnFilterState filters,
    required VnSortState sort,
  }) async {
    saved = filters;
  }

  @override
  Future<void> removeCustomTab(String tabId) async {
    state = state.copyWith(
      customTabs: state.customTabs.where((tab) => tab.id != tabId).toList(),
    );
  }
}
