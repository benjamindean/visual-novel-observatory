import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/tab_order_dialog.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/providers/home_tab_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_filter_providers.dart';
import 'package:visual_novel_observatory/vn/screens/home/widgets/home_tab_order_dialog.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('swiping edits saved filters or asks before removing them', (
    tester,
  ) async {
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
              onPressed: () => TabOrderDialog.show<String>(
                context,
                builder: (_) => const HomeTabOrderDialog(),
              ),
              child: const Text('Open order dialog'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open order dialog'));
    await tester.pumpAndSettle();

    final filter = find.text('My filter');
    await tester.drag(filter, const Offset(310, 0));
    await tester.pumpAndSettle();
    expect(find.text('Edit Filter'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Reorder tabs'), findsOneWidget);

    await tester.drag(filter, const Offset(-310, 0));
    await tester.pumpAndSettle();
    expect(find.text('Remove filter tab?'), findsOneWidget);

    final confirmation = find.ancestor(
      of: find.text('Remove filter tab?'),
      matching: find.byType(AlertDialog),
    );
    await tester.tap(
      find.descendant(of: confirmation, matching: find.text('Cancel')),
    );
    await tester.pumpAndSettle();
    expect(filter, findsOneWidget);

    await tester.drag(filter, const Offset(-310, 0));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: confirmation, matching: find.text('Remove')),
    );
    await tester.pumpAndSettle();
    expect(filter, findsNothing);
    expect(find.text('Reorder tabs'), findsOneWidget);
  });

  testWidgets('the grip reorders rows in a scrollable dialog', (tester) async {
    List<int>? savedOrder;

    await tester.pumpWidget(
      testMaterialApp(
        Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              savedOrder = await TabOrderDialog.show<int>(
                context,
                builder: (_) => TabOrderDialog<int>(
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
        of: find.byType(AlertDialog),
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

class SwipeTestHomeTabs extends HomeTabsNotifier {
  @override
  HomeTabsState build() => const HomeTabsState(
    customTabs: [
      HomeTabDefinition(
        id: 'my_filter',
        title: 'My filter',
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
