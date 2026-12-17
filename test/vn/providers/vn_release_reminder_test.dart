import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:visual_novel_observatory/vn/models/vn_release.dart';
import 'package:visual_novel_observatory/vn/services/vn_release_notifications.dart';
import 'package:visual_novel_observatory/vn/utils/vn_release_reminder_date.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('only future, complete VNDB release dates can be scheduled', () {
    final now = DateTime(2026, 12, 11);

    for (final value in [
      null,
      'TBA',
      '2027',
      '2027-02',
      '2027-02-29',
      '2026-12-10',
      '2026-12-11',
    ]) {
      expect(upcomingReleaseReminderDate(value, now: now), isNull);
    }

    expect(
      upcomingReleaseReminderDate('2028-02-29', now: now),
      DateTime.utc(2028, 2, 29),
    );
  });

  test(
    'uses the release ID and the device zone to schedule and cancel',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      AndroidFlutterLocalNotificationsPlugin.registerWith();

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel(
        'dexterous.com/flutter/local_notifications',
      );
      const timezone = MethodChannel('flutter_timezone');
      final calls = <MethodCall>[];
      var allowed = false;
      var pending = <Map<String, dynamic>>[];

      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        switch (call.method) {
          case 'initialize':
            return true;
          case 'requestNotificationsPermission':
            return allowed;
          case 'zonedSchedule':
            final args = Map<String, dynamic>.from(call.arguments as Map);
            pending.removeWhere((request) => request['id'] == args['id']);
            pending.add(args);
            return null;
          case 'pendingNotificationRequests':
            return pending;
          case 'getNotificationAppLaunchDetails':
            return {
              'notificationLaunchedApp': true,
              'notificationResponse': {
                'notificationId': 42,
                'notificationResponseType': 0,
                'payload': pending.single['payload'],
              },
            };
          case 'cancel':
            final id = (call.arguments as Map)['id'];

            pending.removeWhere((request) => request['id'] == id);
            return null;
        }

        throw PlatformException(code: 'Unexpected method ${call.method}');
      });
      messenger.setMockMethodCallHandler(
        timezone,
        (_) async => {'identifier': 'Europe/Tallinn'},
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      addTearDown(() => messenger.setMockMethodCallHandler(timezone, null));

      final notifications = VnReleaseNotifications(
        FlutterLocalNotificationsPlugin(),
      );
      addTearDown(notifications.dispose);
      const release = VnRelease(
        id: 'r42',
        title: 'Summer Release',
        vns: [VnReleaseVn(id: 'v10', title: 'The Novel')],
      );
      final date = DateTime.utc(DateTime.now().year + 1, 7, 1);
      Future<void> reschedule(ReminderTiming timing) async {
        final reminders = await notifications.scheduledReminders();

        await notifications.reschedule(timing, reminders);
      }

      Future<bool> schedule() =>
          notifications.schedule(release: release, vnId: 'v10', date: date);

      expect(await notifications.scheduledReminders(), isEmpty);
      expect(await schedule(), isFalse);
      expect(
        calls.map((call) => call.method),
        isNot(contains('zonedSchedule')),
      );

      allowed = true;
      expect(await schedule(), isTrue);
      final request = pending.single;

      expect(request['id'], 42);
      expect(request['title'], 'Summer Release releases today!');
      expect(request['body'], 'Tap to open the visual novel page.');
      expect(request['timeZoneName'], 'Europe/Tallinn');
      expect(
        request['scheduledDateTime'],
        startsWith('${date.year}-07-01T09:00'),
      );
      expect(
        (request['platformSpecifics'] as Map)['scheduleMode'],
        'inexactAllowWhileIdle',
      );
      final novel = VnReleaseNotifications.novelFromPayload(
        request['payload'] as String,
      );

      expect(novel?.id, 'v10');
      expect(novel?.title, 'The Novel');
      expect(await notifications.initialPayload(), request['payload']);
      expect(VnReleaseNotifications.novelFromPayload('{broken'), isNull);
      final reminder = (await notifications.scheduledReminders()).single;

      expect(reminder.vnId, 'v10');
      expect(reminder.release.id, release.id);
      expect(reminder.release.title, release.title);
      expect(reminder.release.released, '${date.year}-07-01');
      expect(reminder.release.vns, release.vns);
      await reschedule((minutes: 17 * 60 + 15, dayBefore: true));
      expect(pending, hasLength(2));
      final advance = pending.singleWhere((request) => request['id'] == -42);
      final onRelease = pending.singleWhere((request) => request['id'] == 42);

      expect(
        advance['scheduledDateTime'],
        startsWith('${date.year}-06-30T17:15'),
      );
      expect(advance['title'], 'Summer Release releases tomorrow!');
      expect(
        onRelease['scheduledDateTime'],
        startsWith('${date.year}-07-01T17:15'),
      );
      expect(await notifications.scheduledReminders(), [reminder]);
      expect(
        VnReleaseNotifications.novelFromPayload(advance['payload'] as String),
        novel,
      );
      await reschedule((minutes: 0, dayBefore: false));
      expect(
        pending.single['scheduledDateTime'],
        startsWith('${date.year}-07-01T00:00'),
      );
      await reschedule((minutes: 600, dayBefore: true));
      await notifications.cancel('r42');
      expect(pending, isEmpty);

      // Midnight today in Tallinn has passed, so tomorrow only needs one alert.
      final now = tz.TZDateTime.now(tz.getLocation('Europe/Tallinn'));
      final tomorrow = DateTime.utc(now.year, now.month, now.day + 1);

      await notifications.schedule(
        release: release,
        vnId: 'v10',
        date: tomorrow,
        timing: (minutes: 0, dayBefore: true),
      );
      expect(pending.single['id'], 42);

      // Moving today's pending reminder to an hour that passed must cancel it.
      final today = DateTime.utc(now.year, now.month, now.day);
      final payload = jsonDecode(pending.single['payload'] as String) as Map;

      pending.single['payload'] = jsonEncode({
        ...payload,
        'released': today.toIso8601String().split('T').first,
      });
      await reschedule((minutes: 0, dayBefore: false));
      expect(pending, isEmpty);

      await schedule();
      pending.addAll([
        {'id': 5, 'payload': '{broken'},
        {'id': 6, 'payload': request['payload']},
        {
          'id': 7,
          'payload': jsonEncode({
            'type': 'release',
            'vnId': 'v20',
            'vnTitle': 'Earlier novel',
            'releaseId': 'r7',
            'reminderTime': DateTime(date.year, 2, 1, 9).millisecondsSinceEpoch,
          }),
        },
      ]);
      final sorted = await notifications.scheduledReminders();

      expect(sorted.map((item) => item.release.id), ['r7', 'r42']);
      expect(sorted.first.release.title, 'Earlier novel');
      expect(sorted.first.release.released, '${date.year}-02-01');
      await notifications.cancel('r42');
      expect(
        (await notifications.scheduledReminders()).single.release.id,
        'r7',
      );
    },
  );
}
