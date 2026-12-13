import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/manage_tabs_sheet.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/providers/home_tab_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_filter_providers.dart';
import 'package:visual_novel_observatory/vn/screens/home/widgets/home_manage_tabs_sheet.dart';

import '../../helpers/test_harness.dart';

void main() {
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

class SwipeTestHomeTabs extends HomeTabsNotifier {
  @override
  HomeTabsState build() => const HomeTabsState(
    customTabs: [
      HomeTabDefinition(
        id: 'my_filter',
        title: longFilterName,
        filters: VnFilterState(),
        sort: VnSortState(field: 'rating'),
        isCustom: true,
      ),
    ],
    selectedTabId: HomeTabIds.mostPopular,
  );

  @override
  Future<void> removeCustomTab(String tabId) async {
    state = state.copyWith(
      customTabs: state.customTabs.where((tab) => tab.id != tabId).toList(),
    );
  }
}
