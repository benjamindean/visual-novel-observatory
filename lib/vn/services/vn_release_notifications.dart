import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/updates/app_update_release.dart';
import '../models/visual_novel.dart';
import '../models/vn_release.dart';

typedef ReminderTiming = ({int minutes, bool dayBefore});

const defaultReminderTiming = (minutes: 9 * 60, dayBefore: false);

typedef ScheduledReleaseReminder = ({VnRelease release, String vnId});

final releaseNotificationsProvider = Provider<VnReleaseNotifications>((ref) {
  final notifications = VnReleaseNotifications(
    FlutterLocalNotificationsPlugin(),
  );

  ref.onDispose(notifications.dispose);
  return notifications;
});

class VnReleaseNotifications {
  VnReleaseNotifications(this._plugin);

  static const _scene = MethodChannel('observatory/release_notification_scene');
  static const _icon = 'ic_release_reminder';
  static final _maxReleaseTime = DateTime.utc(10000).millisecondsSinceEpoch;
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'release_reminders',
      'Visual novel releases',
      channelDescription: 'Release day reminders for visual novels',
      icon: _icon,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin;
  final _opened = StreamController<String>.broadcast();
  Future<void>? _initialization;
  bool _hasTimeZones = false;

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Stream<String> get opened => _opened.stream;

  void dispose() => unawaited(_opened.close());

  Future<void> _ensureInitialized() async {
    try {
      await (_initialization ??= _initialize());
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<void> _initialize() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;

        if (payload != null && !_opened.isClosed) {
          _opened.add(payload);
        }
      },
    );
  }

  Future<String?> initialPayload() async {
    await _ensureInitialized();
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final payload = launch?.didNotificationLaunchApp == true
        ? launch?.notificationResponse?.payload
        : null;

    if (payload != null || defaultTargetPlatform != TargetPlatform.iOS) {
      return payload;
    }

    // A cold UIScene connection can carry the response before plugin registration.
    return _scene.invokeMethod<String>('takeLaunchPayload');
  }

  static Map<String, dynamic>? _releasePayload(String? payload) {
    if (payload == null) {
      return null;
    }

    try {
      final data = jsonDecode(payload);

      if (data
          case {
            'type': 'release',
            'vnId': final String id,
            'vnTitle': String(),
          }
          when RegExp(r'^v\d+$').hasMatch(id)) {
        return data as Map<String, dynamic>;
      }
    } on FormatException {
      return null;
    }

    return null;
  }

  static VisualNovel? novelFromPayload(String payload) {
    final data = _releasePayload(payload);

    return data == null
        ? null
        : VisualNovel(
            id: data['vnId'] as String,
            title: data['vnTitle'] as String,
          );
  }

  // The positive ID is the release-day alert and identifies the release in
  // Settings. Its negative counterpart is the optional advance alert.
  int _notificationId(String releaseId) => int.parse(releaseId.substring(1));

  Future<List<ScheduledReleaseReminder>> scheduledReminders() async {
    await _ensureInitialized();
    final requests = await _plugin.pendingNotificationRequests();
    final reminders = <ScheduledReleaseReminder>[];

    for (final request in requests) {
      final data = _releasePayload(request.payload);

      if (data
          case {
            'vnId': final String vnId,
            'vnTitle': final String vnTitle,
            'releaseId': final String releaseId,
            'reminderTime': final int time,
          }
          when releaseId == 'r${request.id}' &&
              time > 0 &&
              time < _maxReleaseTime) {
        // Older reminders only stored the scheduled instant and novel title.
        final date = DateTime.fromMillisecondsSinceEpoch(time);
        final release = VnRelease(
          id: releaseId,
          title: data['releaseTitle'] is String
              ? data['releaseTitle'] as String
              : vnTitle,
          released: data['released'] is String
              ? data['released'] as String
              : date.toIso8601String().split('T').first,
          vns: [VnReleaseVn(id: vnId, title: vnTitle)],
        );

        reminders.add((release: release, vnId: vnId));
      }
    }

    return reminders
      ..sort((a, b) => a.release.released!.compareTo(b.release.released!));
  }

  Future<bool> _requestPermission() async {
    final allowed = switch (defaultTargetPlatform) {
      TargetPlatform.android =>
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission(),
      TargetPlatform.iOS =>
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true),
      _ => false,
    };

    return allowed == true;
  }

  Future<bool> showAppUpdate({
    required String version,
    required String tag,
    required bool requestPermission,
  }) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }

    await _ensureInitialized();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (android == null) {
      return false;
    }

    final allowed =
        await android.areNotificationsEnabled() == true ||
        (requestPermission &&
            await android.requestNotificationsPermission() == true);

    if (!allowed) {
      return false;
    }

    // ID zero is reserved for app updates; VN reminder IDs are nonzero.
    await _plugin.show(
      id: 0,
      title: 'Observatory update available',
      body: 'Version $version is available. Tap to view the release.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'app_updates',
          'App updates',
          channelDescription:
              'New Android versions of Visual Novel Observatory',
          icon: _icon,
        ),
      ),
      payload: '$appUpdatePayloadPrefix$tag',
    );

    return true;
  }

  Future<bool> schedule({
    required VnRelease release,
    required String vnId,
    required DateTime date,
    ReminderTiming timing = defaultReminderTiming,
  }) async {
    await _ensureInitialized();
    if (!await _requestPermission()) {
      return false;
    }

    final location = await _localZone();

    try {
      return await _scheduleAlerts(
        (release: release, vnId: vnId),
        date,
        timing,
        location,
      );
    } catch (_) {
      await cancel(release.id);
      rethrow;
    }
  }

  Future<void> reschedule(
    ReminderTiming timing,
    List<ScheduledReleaseReminder> reminders,
  ) async {
    if (reminders.isEmpty) {
      return;
    }

    final location = await _localZone();

    for (final reminder in reminders) {
      final date = DateTime.tryParse(reminder.release.released!);

      if (date != null) {
        await _scheduleAlerts(reminder, date, timing, location);
      }
    }
  }

  Future<tz.Location> _localZone() async {
    if (!_hasTimeZones) {
      tz_data.initializeTimeZones();
      _hasTimeZones = true;
    }

    final zone = await FlutterTimezone.getLocalTimezone();

    return tz.getLocation(zone.identifier);
  }

  Future<bool> _scheduleAlerts(
    ScheduledReleaseReminder reminder,
    DateTime date,
    ReminderTiming timing,
    tz.Location location,
  ) async {
    final id = _notificationId(reminder.release.id);

    // Construct both dates in local calendar time, even across a DST change.
    tz.TZDateTime at(int day) => tz.TZDateTime(
      location,
      date.year,
      date.month,
      day,
      timing.minutes ~/ 60,
      timing.minutes % 60,
    );

    final onRelease = at(date.day);
    final before = at(date.day - 1);
    final now = DateTime.now();

    if (!onRelease.isAfter(now)) {
      await cancel(reminder.release.id);

      return false;
    }

    await _scheduleAlert(id, reminder, date, onRelease);

    if (timing.dayBefore && before.isAfter(now)) {
      await _scheduleAlert(-id, reminder, date, before);
    } else {
      await _plugin.cancel(id: -id);
    }

    return true;
  }

  Future<void> _scheduleAlert(
    int id,
    ScheduledReleaseReminder reminder,
    DateTime date,
    tz.TZDateTime reminderTime,
  ) async {
    final (:release, :vnId) = reminder;
    final vnTitle =
        release.vns.where((vn) => vn.id == vnId).firstOrNull?.title ??
        release.title;

    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: reminderTime,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: id < 0
          ? '${release.title} releases tomorrow!'
          : '${release.title} releases today!',
      body: 'Tap to open the visual novel page.',
      payload: jsonEncode({
        'type': 'release',
        'vnId': vnId,
        'vnTitle': vnTitle,
        'releaseId': release.id,
        'releaseTitle': release.title,
        'released': date.toIso8601String().split('T').first,
        'reminderTime': reminderTime.millisecondsSinceEpoch,
      }),
    );
  }

  Future<void> cancel(String releaseId) async {
    final id = _notificationId(releaseId);

    await _ensureInitialized();
    await _plugin.cancel(id: -id);
    await _plugin.cancel(id: id);
  }
}
