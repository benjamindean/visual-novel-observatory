import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/auth/providers/auth_provider.dart';
import 'package:visual_novel_observatory/core/navigation/app_navigation_scope.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_ulist_entry.dart';
import 'package:visual_novel_observatory/vn/models/vndb_label.dart';
import 'package:visual_novel_observatory/vn/providers/library_sort_provider.dart';
import 'package:visual_novel_observatory/vn/providers/vn_filter_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_ulist_providers.dart';
import 'package:visual_novel_observatory/vn/screens/library/widgets/library_bottom_tab_bar.dart';
import 'package:visual_novel_observatory/vn/screens/library/widgets/library_data_view.dart';
import 'package:visual_novel_observatory/vn/screens/library/widgets/library_sort_button.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('large three-digit counts fit inside the Library tab', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          libraryVnCountByLabelProvider(1).overrideWithValue(100),
        ],
        child: MaterialApp(
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            child: const DefaultTabController(
              length: 1,
              child: Scaffold(
                body: SizedBox(
                  height: 48,
                  child: LibraryBottomTabBar(
                    activeLabels: [VndbLabel(id: 1, label: 'Playing')],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final count = tester.getRect(find.text('100'));
    final tab = tester.getRect(find.byType(Tab));

    expect(count.height, greaterThan(18));
    expect(tab.contains(count.topLeft), isTrue);
    expect(count.bottom, lessThanOrEqualTo(tab.bottom));
    expect(tester.takeException(), isNull);
  });

  for (final direction in TextDirection.values) {
    testWidgets(
      'sort rows align with the title and close button in $direction',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              librarySortProvider.overrideWithBuild(
                (_, _) => const VnSortState(field: 'added'),
              ),
            ],
            child: MaterialApp(
              builder: (_, child) =>
                  Directionality(textDirection: direction, child: child!),
              home: const Scaffold(body: LibrarySortButton()),
            ),
          ),
        );
        await tester.tap(find.byTooltip('Sort Library'));
        await tester.pumpAndSettle();

        double start(String text) {
          final rect = tester.getRect(find.text(text));

          return direction == TextDirection.ltr ? rect.left : rect.right;
        }

        expect(find.textContaining('reverse the order'), findsNothing);
        for (final title in librarySortFields.values) {
          expect(start(title), start('Sort Library'));
        }
        expect(
          tester.getCenter(find.byIcon(Icons.arrow_downward_rounded)).dx,
          tester.getCenter(find.byTooltip('Close')).dx,
        );
      },
    );
  }

  for (final (label, connected) in [
    (1, true),
    (2, true),
    (null, true),
    (1, false),
  ]) {
    testWidgets('pull sync for label $label when connected is $connected', (
      tester,
    ) async {
      final library = LibraryTestList();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(() => _LibraryAuth(connected)),
            librarySortProvider.overrideWithBuild(
              (_, _) => const VnSortState(field: 'added'),
            ),
            settingsProvider.overrideWith(
              () => TestSettingsNotifier(SettingsState()),
            ),
            userUlistProvider.overrideWith(() => library),
          ],
          child: testMaterialApp(
            DefaultTabController(
              length: 1,
              child: LibraryDataView(
                activeLabels: [
                  if (label != null) VndbLabel(id: label, label: 'Playing'),
                ],
              ),
            ),
          ),
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(LibraryDataView)),
      );

      await container.read(authProvider.future);
      await container.read(userUlistProvider.future);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 130));
      await tester.pumpAndSettle();

      expect(library.syncs, connected ? 1 : 0);
    });
  }

  testWidgets(
    'Library tabs follow the grid without jumping on small reversals',
    (
      tester,
    ) async {
      List<int>? savedOrder;
      int? selectedId;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsProvider.overrideWith(
              () => TestSettingsNotifier(SettingsState()),
            ),
            userUlistProvider.overrideWith(LibraryTestList.new),
            librarySortProvider.overrideWithBuild(
              (_, _) => const VnSortState(field: 'added'),
            ),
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
              child: DefaultTabController(
                length: 2,
                child: Scaffold(
                  body: LibraryDataView(
                    activeLabels: const [
                      VndbLabel(id: 1, label: 'Playing'),
                      VndbLabel(id: 2, label: 'Finished'),
                    ],
                    onReorder: (order, labelId) async {
                      savedOrder = order;
                      selectedId = labelId;
                    },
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

      await tester.longPress(
        find.descendant(of: tabBar, matching: find.text('Finished')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Manage Tabs'), findsOneWidget);

      final dragHandle = find.byIcon(Icons.drag_indicator_rounded).last;
      final gesture = await tester.startGesture(tester.getCenter(dragHandle));
      for (var step = 0; step < 10; step++) {
        await gesture.moveBy(const Offset(0, -10));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(savedOrder, [2, 1]);
      expect(selectedId, 1);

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
  int syncs = 0;

  @override
  Future<void> syncUserListAndData({bool showLoading = true}) async {
    syncs++;
  }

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

class _LibraryAuth extends AuthNotifier {
  _LibraryAuth(this.connected);

  final bool connected;

  @override
  Future<AuthState> build() async => connected
      ? const AuthState(userId: 'u1', token: 'test-token', username: 'Reader')
      : const AuthState();
}
