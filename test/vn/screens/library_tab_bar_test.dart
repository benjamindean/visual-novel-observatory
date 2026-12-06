import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/navigation/app_navigation_scope.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_ulist_entry.dart';
import 'package:visual_novel_observatory/vn/models/vndb_label.dart';
import 'package:visual_novel_observatory/vn/providers/vn_ulist_providers.dart';
import 'package:visual_novel_observatory/vn/screens/library/widgets/library_bottom_tab_bar.dart';
import 'package:visual_novel_observatory/vn/screens/library/widgets/library_data_view.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets(
    'Library tabs follow the grid without jumping on small reversals',
    (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsProvider.overrideWith(
              () => TestSettingsNotifier(SettingsState()),
            ),
            userUlistProvider.overrideWith(LibraryTestList.new),
          ],
          child: MaterialApp(
            home: AppNavigationScope(
              navigationBar: NavigationBar(
                height: AppNavigationScope.defaultBarHeight,
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
                  NavigationDestination(
                    icon: Icon(Icons.library_books),
                    label: 'Library',
                  ),
                ],
              ),
              child: const DefaultTabController(
                length: 2,
                child: Scaffold(
                  body: LibraryDataView(
                    activeLabels: [
                      VndbLabel(id: 1, label: 'Playing'),
                      VndbLabel(id: 2, label: 'Finished'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewport = find.byKey(const PageStorageKey('library_grid_1'));
      final tabBar = find.byType(LibraryBottomTabBar).hitTestable();
      final navigationBar = find.byType(NavigationBar).hitTestable();
      final listHeight = tester.getSize(viewport).height;

      expect(tabBar, findsOneWidget);
      expect(navigationBar, findsOneWidget);

      final drag = await tester.startGesture(tester.getCenter(viewport));
      await drag.moveBy(const Offset(0, -40));
      await drag.moveBy(const Offset(0, -120));
      await tester.pumpAndSettle();

      expect(tabBar, findsNothing);
      expect(navigationBar, findsNothing);
      expect(tester.getSize(viewport).height, listHeight);

      await drag.moveBy(const Offset(0, 4));
      await tester.pumpAndSettle();

      expect(tabBar, findsNothing);
      expect(navigationBar, findsNothing);

      await drag.moveBy(const Offset(0, 36));
      await tester.pumpAndSettle();

      expect(tabBar, findsOneWidget);
      expect(navigationBar, findsOneWidget);
      expect(tester.getSize(viewport).height, listHeight);
      await drag.up();
      await tester.pumpAndSettle();

      await tester.drag(viewport, const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(tabBar, findsNothing);
      expect(navigationBar, findsNothing);

      final scroll = tester.state<ScrollableState>(
        find.descendant(of: viewport, matching: find.byType(Scrollable)),
      );

      scroll.position.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.drag(viewport, const Offset(0, -180));
      await tester.pumpAndSettle();

      expect(tabBar, findsNothing);
      expect(navigationBar, findsNothing);

      await tester.drag(viewport, const Offset(-570, 0));
      await tester.pumpAndSettle();

      final emptyTab = find.byKey(
        const PageStorageKey('library_empty_scroll_2'),
      );

      expect(emptyTab.hitTestable(), findsOneWidget);
      expect(tabBar, findsOneWidget);
      expect(navigationBar, findsOneWidget);

      await tester.drag(emptyTab, const Offset(0, -250));
      await tester.pumpAndSettle();

      expect(tabBar, findsOneWidget);
      expect(navigationBar, findsOneWidget);
    },
  );
}

class LibraryTestList extends UserUlistNotifier {
  @override
  Future<UserUlistState> build() async {
    return UserUlistState(
      entries: {
        for (var index = 0; index < 24; index++)
          'v$index': VnUlistEntry(
            id: 'v$index',
            added: index,
            labels: const [1],
            vn: VisualNovel(id: 'v$index', title: 'Novel $index'),
          ),
      },
    );
  }
}
