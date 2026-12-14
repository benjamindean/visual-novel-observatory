import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/navigation/app_navigation_scope.dart';
import 'package:visual_novel_observatory/core/widgets/manage_tab_tile.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/providers/home_tab_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_list_providers.dart';
import 'package:visual_novel_observatory/vn/screens/home/widgets/home_bottom_tab_bar.dart';
import 'package:visual_novel_observatory/vn/screens/home/widgets/home_tabbed_view.dart';
import 'package:visual_novel_observatory/vn/screens/home/widgets/home_vn_tab_view.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('only Upcoming Releases cards show dates instead of ratings', (
    tester,
  ) async {
    final tabs = builtInHomeTabs();
    final list = VnListState.initial().copyWith(
      vns: const [
        VisualNovel(id: 'v1', title: 'Winter', released: '2099-01-21'),
        VisualNovel(
          id: 'v2',
          title: 'Summer',
          released: '2099-07',
          rating: 8.5,
        ),
        VisualNovel(id: 'v3', title: 'Later', released: '2100'),
        VisualNovel(id: 'v4', title: 'Undated'),
      ],
      hasMore: false,
    );

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Future<void> openTab(String id) async {
      final tab = tabs.singleWhere((tab) => tab.id == id);

      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(id),
          overrides: [
            settingsProvider.overrideWithBuild((_, _) => SettingsState()),
            homeVnListProvider(id).overrideWithBuild((_, _) => list),
          ],
          child: testMaterialApp(HomeVnTabView(tab: tab)),
        ),
      );
      await tester.pumpAndSettle();
    }

    await openTab(HomeTabIds.upcomingReleases);
    for (final date in ['21 Jan 2099', 'Jul 2099', '2100', 'TBA']) {
      expect(find.text(date), findsOneWidget);
    }
    expect(find.text('No Rating'), findsNothing);
    expect(find.text('8.5'), findsNothing);

    await openTab(HomeTabIds.recentlyReleased);
    expect(find.text('21 Jan 2099'), findsNothing);
    expect(find.text('No Rating'), findsNWidgets(3));
    expect(find.text('8.5'), findsOneWidget);
  });

  testWidgets(
    'Home tabs follow the scroll direction without resizing the list',
    (
      tester,
    ) async {
      final haptics = <Object?>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }

        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsProvider.overrideWith(
              () => TestSettingsNotifier(SettingsState()),
            ),
            homeTabsProvider.overrideWith(TestHomeTabs.new),
            homeVnListProvider.overrideWith2(TestHomeVnList.new),
          ],
          child: MaterialApp(
            home: AppNavigationScope(
              navigationBar: NavigationBar(
                height: AppNavigationScope.defaultBarHeight,
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
                  NavigationDestination(
                    icon: Icon(Icons.search),
                    label: 'Search',
                  ),
                ],
              ),
              child: const HomeTabbedView(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewport = find.byKey(
        const PageStorageKey('home_tab_scroll_most_popular'),
      );
      final tabBar = find.byType(HomeBottomTabBar).hitTestable();
      final navigationBar = find.byType(NavigationBar).hitTestable();
      final listHeight = tester.getSize(viewport).height;

      expect(tabBar, findsOneWidget);
      expect(navigationBar, findsOneWidget);
      await tester.drag(viewport, const Offset(0, -250));
      await tester.pumpAndSettle();

      expect(tabBar, findsNothing);
      expect(navigationBar, findsNothing);
      expect(tester.getSize(viewport).height, listHeight);

      await tester.drag(viewport, const Offset(0, 120));
      await tester.pumpAndSettle();

      expect(tabBar, findsOneWidget);
      expect(navigationBar, findsOneWidget);
      expect(tester.getSize(viewport).height, listHeight);

      await tester.longPress(
        find.descendant(of: tabBar, matching: find.text('Most Popular')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Manage Tabs'), findsOneWidget);
      expect(find.text('New Tab'), findsNothing);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      expect(
        tester.getTopLeft(find.text('Manage Tabs')).dx,
        tester.getTopLeft(find.byType(ManageTabTile).first).dx,
      );

      final dragHandle = find.byIcon(Icons.drag_indicator_rounded).first;
      final gesture = await tester.startGesture(tester.getCenter(dragHandle));
      for (var step = 0; step < 15; step++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final state = ProviderScope.containerOf(
        tester.element(find.byType(HomeTabbedView)),
      ).read(homeTabsProvider);
      expect(state.selectedTabId, HomeTabIds.mostPopular);
      expect(state.tabOrder.last, HomeTabIds.mostPopular);
      expect(state.tabs.first.id, HomeTabIds.createFilter);
    },
  );
}

class TestHomeTabs extends HomeTabsNotifier {
  @override
  HomeTabsState build() => const HomeTabsState(
    customTabs: [],
    selectedTabId: HomeTabIds.mostPopular,
    tabOrder: [
      HomeTabIds.mostPopular,
      HomeTabIds.recentlyReleased,
      HomeTabIds.createFilter,
      HomeTabIds.upcomingReleases,
    ],
  );

  @override
  Future<void> reorderTabs(List<String> order) async {
    state = state.copyWith(tabOrder: order);
  }
}

class TestHomeVnList extends HomeVnListNotifier {
  TestHomeVnList(super.tabId);

  @override
  VnListState build() {
    return VnListState.initial().copyWith(
      vns: [
        for (var index = 0; index < 24; index++)
          VisualNovel(id: 'v$index', title: 'Novel $index'),
      ],
      hasMore: false,
    );
  }
}
