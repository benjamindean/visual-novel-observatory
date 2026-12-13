import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/app_notice_host.dart';
import 'package:visual_novel_observatory/settings/screens/settings/release_notifications_tile.dart';
import 'package:visual_novel_observatory/vn/models/vn_release.dart';
import 'package:visual_novel_observatory/vn/providers/vn_release_reminder_provider.dart';
import 'package:visual_novel_observatory/vn/services/vn_release_notifications.dart';

void main() {
  testWidgets('disabled when empty, with retry if the device query fails', (
    tester,
  ) async {
    final notifications = _Notifications()..failRead = true;

    await tester.pumpWidget(_app(notifications));
    await tester.pumpAndSettle();
    expect(find.text('Could not load release notifications.'), findsOneWidget);
    notifications.failRead = false;
    await tester.tap(find.byTooltip('Retry loading notifications'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Retry loading notifications'), findsNothing);
    expect(tester.widget<ListTile>(_tile).enabled, isFalse);
    await tester.tap(_tile);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('reminders update immediately and can be restored in the sheet', (
    tester,
  ) async {
    final notifications = _Notifications()..pending.add(_reminder);

    await tester.pumpWidget(_app(notifications));
    await tester.pumpAndSettle();
    expect(tester.widget<ListTile>(_tile).enabled, isTrue);
    await tester.tap(_tile);
    await tester.pumpAndSettle();
    expect(find.text('Release Notifications'), findsOneWidget);
    expect(find.text('Summer release'), findsOneWidget);
    expect(find.text('1 Jul 2099'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    expect(notifications.reads, 1);

    await tester.tap(find.byTooltip('Remove release reminder'));
    await tester.pumpAndSettle();
    expect(notifications.pending, isEmpty);
    expect(find.text('No release notifications scheduled'), findsOneWidget);
    expect(find.text('Summer release'), findsNothing);

    await tester.tap(find.text('Show disabled notifications'));
    await tester.pumpAndSettle();
    notifications.allowed = false;
    await tester.tap(find.byTooltip('Remind me on release day'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Allow Observatory'), findsOneWidget);
    expect(notifications.pending, isEmpty);

    notifications.allowed = true;
    await tester.tap(find.byTooltip('Remind me on release day'));
    await tester.pumpAndSettle();
    expect(notifications.pending.single, _reminder);
    expect(find.text('Reminder set for 1 Jul 2099.'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_active_rounded), findsNWidgets(2));

    await tester.tap(find.byTooltip('Remove release reminder'));
    await tester.pumpAndSettle();
    expect(find.text('No release notifications scheduled'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(tester.widget<ListTile>(_tile).enabled, isFalse);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('resuming checks for delivered reminders on the device', (
    tester,
  ) async {
    final notifications = _Notifications()..pending.add(_reminder);

    await tester.pumpWidget(_app(notifications));
    await tester.pumpAndSettle();
    expect(tester.widget<ListTile>(_tile).enabled, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    notifications.pending.clear();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(tester.widget<ListTile>(_tile).enabled, isFalse);
  });
}

final _tile = find.widgetWithText(ListTile, 'Manage Release Notifications');
const _reminder = (
  vnId: 'v17',
  release: VnRelease(
    id: 'r1',
    title: 'Summer release',
    released: '2099-07-01',
  ),
);

Widget _app(_Notifications notifications) => ProviderScope(
  overrides: [
    releaseNotificationsProvider.overrideWithValue(notifications),
    reminderTimingProvider.overrideWithBuild((_, _) => defaultReminderTiming),
  ],
  child: MaterialApp(
    builder: (_, child) => AppNoticeHost(child: child!),
    home: const Scaffold(body: ReleaseNotificationsTile()),
  ),
);

class _Notifications extends Fake implements VnReleaseNotifications {
  final pending = <ScheduledReleaseReminder>[];
  bool failRead = false;
  bool allowed = true;
  int reads = 0;

  @override
  Future<List<ScheduledReleaseReminder>> scheduledReminders() async {
    reads++;
    if (failRead) {
      throw Exception('Unavailable');
    }

    return pending.toList();
  }

  @override
  Future<bool> schedule({
    required VnRelease release,
    required String vnId,
    required DateTime date,
    ReminderTiming timing = defaultReminderTiming,
  }) async {
    if (allowed) {
      pending.add((release: release, vnId: vnId));
    }

    return allowed;
  }

  @override
  Future<void> cancel(String releaseId) async {
    pending.removeWhere((entry) => entry.release.id == releaseId);
  }
}
