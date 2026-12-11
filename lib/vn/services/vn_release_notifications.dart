import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/visual_novel.dart';
import '../models/vn_release.dart';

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

  static VisualNovel? novelFromPayload(String payload) {
    try {
      final data = jsonDecode(payload);

      if (data
          case {
            'type': 'release',
            'vnId': final String id,
            'vnTitle': final String title,
          }
          when RegExp(r'^v\d+$').hasMatch(id)) {
        return VisualNovel(id: id, title: title);
      }
    } on FormatException {
      return null;
    }

    return null;
  }

  // Reserve the numeric VNDB release ID for its one local reminder.
  int _notificationId(String releaseId) => int.parse(releaseId.substring(1));

  Future<bool> isScheduled(String releaseId) async {
    await _ensureInitialized();
    final id = _notificationId(releaseId);
    final requests = await _plugin.pendingNotificationRequests();

    return requests.any((request) => request.id == id);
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

  Future<bool> schedule({
    required VnRelease release,
    required String vnId,
    required DateTime date,
  }) async {
    await _ensureInitialized();
    if (!await _requestPermission()) {
      return false;
    }

    if (!_hasTimeZones) {
      tz_data.initializeTimeZones();
      _hasTimeZones = true;
    }

    final zone = await FlutterTimezone.getLocalTimezone();
    final location = tz.getLocation(zone.identifier);
    final reminderTime = tz.TZDateTime(
      location,
      date.year,
      date.month,
      date.day,
      9,
    );
    final vnTitle =
        release.vns.where((vn) => vn.id == vnId).firstOrNull?.title ??
        release.title;

    await _plugin.zonedSchedule(
      id: _notificationId(release.id),
      scheduledDate: reminderTime,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: '${release.title} releases today!',
      body: 'Tap to open the visual novel page.',
      payload: jsonEncode({
        'type': 'release',
        'vnId': vnId,
        'vnTitle': vnTitle,
        'releaseId': release.id,
        'reminderTime': reminderTime.millisecondsSinceEpoch,
      }),
    );
    return true;
  }

  Future<void> cancel(String releaseId) async {
    await _ensureInitialized();
    await _plugin.cancel(id: _notificationId(releaseId));
  }
}
