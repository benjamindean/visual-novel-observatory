import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/auth/providers/auth_provider.dart';
import 'package:visual_novel_observatory/core/widgets/manage_tab_tile.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/settings/screens/settings/settings_screen.dart';
import 'package:visual_novel_observatory/vn/models/vndb_label.dart';
import 'package:visual_novel_observatory/vn/providers/home_tab_providers.dart';
import 'package:visual_novel_observatory/vn/providers/library_tab_order_provider.dart';
import 'package:visual_novel_observatory/vn/providers/vn_release_reminder_provider.dart';
import 'package:visual_novel_observatory/vn/providers/vn_ulist_providers.dart';
import 'package:visual_novel_observatory/vn/services/vn_release_notifications.dart';

import '../helpers/test_harness.dart';

void main() {
  testWidgets('Layout opens the Home and Library tab managers', (tester) async {
    List<int>? savedOrder;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_ConnectedAuth.new),
          homeTabsProvider.overrideWith(_HomeTabs.new),
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
          userUlistProvider.overrideWithBuild((_, _) => const UserUlistState()),
          reminderTimingProvider.overrideWithBuild(
            (_, _) => defaultReminderTiming,
          ),
          ulistLabelsProvider.overrideWithValue(const [
            VndbLabel(id: 1, label: 'Playing'),
            VndbLabel(id: 2, label: 'Finished'),
            VndbLabel(id: 7, label: 'Voted'),
          ]),
          libraryTabOrderProvider.overrideWith2(
            (id) => _LibraryTabOrder(id, (order) => savedOrder = order),
          ),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final layout = find.text('LAYOUT');
    final homeAction = find.text('Manage Home Tabs');

    await tester.scrollUntilVisible(layout, 80);
    await tester.pumpAndSettle();
    expect(layout.hitTestable(), findsOneWidget);
    await tester.tap(homeAction.hitTestable());
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Manage Tabs'), findsOneWidget);
    expect(find.text('Most Popular'), findsOneWidget);
    expect(find.text('New Tab'), findsNothing);
    final save = find.widgetWithText(ElevatedButton, 'Save');

    expect(tester.getSize(save).height, greaterThanOrEqualTo(52));
    expect(
      tester.getSize(save).width,
      tester.getSize(find.byType(ManageTabTile).first).width,
    );
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    final libraryAction = find.text('Manage Library Tabs');

    await tester.ensureVisible(libraryAction);
    await tester.pumpAndSettle();
    await tester.tap(libraryAction);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Playing'), findsOneWidget);
    expect(find.text('Finished'), findsOneWidget);
    expect(find.text('Voted'), findsOneWidget);

    final grip = find.byIcon(Icons.drag_indicator_rounded).at(1);
    final drag = await tester.startGesture(tester.getCenter(grip));

    for (var step = 0; step < 9; step++) {
      await drag.moveBy(const Offset(0, -10));
      await tester.pump(const Duration(milliseconds: 16));
    }

    await drag.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(savedOrder, [2, 1, 7]);
  });
}

class _ConnectedAuth extends AuthNotifier {
  @override
  Future<AuthState> build() async => const AuthState(
    token: 'test-token',
    username: 'Test',
    userId: 'u1',
  );
}

class _HomeTabs extends HomeTabsNotifier {
  @override
  HomeTabsState build() => const HomeTabsState(
    customTabs: [],
    selectedTabId: HomeTabIds.mostPopular,
  );
}

class _LibraryTabOrder extends LibraryTabOrderNotifier {
  _LibraryTabOrder(super.userId, this.onSave);

  final ValueChanged<List<int>> onSave;

  @override
  List<int> build() => const [];

  @override
  Future<void> save(List<int> order, [int? selectedLabelId]) async {
    onSave(order);
  }
}
