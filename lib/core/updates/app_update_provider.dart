import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../vn/services/vn_release_notifications.dart';
import '../storage/app_storage.dart';
import 'app_update_release.dart';

typedef AppUpdateResult = ({String installedVersion, AppUpdateRelease? update});

final androidUpdatesProvider =
    NotifierProvider<AndroidUpdatesNotifier, AsyncValue<AppUpdateResult?>>(
      AndroidUpdatesNotifier.new,
    );

class AndroidUpdatesNotifier extends Notifier<AsyncValue<AppUpdateResult?>> {
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static const _lastCheckKey = 'app_update_last_check';
  static const _notifiedVersionKey = 'app_update_notified_version';
  static const _permissionRequestedKey = 'app_update_permission_requested';
  static const _checkInterval = Duration(hours: 6);
  static const _retryInterval = Duration(minutes: 15);

  Future<AppUpdateResult>? _inFlight;
  DateTime? _lastAttempt;

  @override
  AsyncValue<AppUpdateResult?> build() => const AsyncData(null);

  Future<void> check({bool manual = false}) async {
    if (!isSupported || _inFlight != null) {
      return;
    }

    final box = AppStorage.mainBox;
    final now = DateTime.now();
    final lastCheck = box.get(_lastCheckKey);
    final lastAttempt = _lastAttempt;

    if (!manual &&
        ((lastCheck is DateTime &&
                now.difference(lastCheck) < _checkInterval &&
                !lastCheck.isAfter(now)) ||
            (lastAttempt != null &&
                now.difference(lastAttempt) < _retryInterval))) {
      return;
    }

    _lastAttempt = now;
    state = const AsyncLoading();

    try {
      final result = await (_inFlight = _fetchUpdate());

      if (!ref.mounted) {
        return;
      }

      state = AsyncData(result);
      await box.put(_lastCheckKey, now);

      if (!ref.mounted) {
        return;
      }

      final update = result.update;

      if (!manual &&
          update != null &&
          box.get(_notifiedVersionKey) != update.version) {
        await _notify(update);
      }
    } catch (error, stackTrace) {
      if (ref.mounted) {
        state = AsyncError(error, stackTrace);
      }
    } finally {
      _inFlight = null;
    }
  }

  Future<AppUpdateResult> _fetchUpdate() async {
    final package = await PackageInfo.fromPlatform();
    final installed = parseAppVersion(package.version);

    if (installed == null) {
      throw const FormatException('Unknown installed app version.');
    }

    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'VisualNovelObservatory',
        },
      ),
    );

    try {
      final response = await dio.get<List<dynamic>>(
        'https://api.github.com/repos/benjamindean/visual-novel-observatory/releases',
        queryParameters: {'per_page': 30},
      );
      final releases = response.data;

      if (releases == null) {
        throw const FormatException('Invalid GitHub releases response.');
      }

      return (
        installedVersion: formatAppVersion(installed),
        update: latestAndroidUpdate(releases, installed),
      );
    } finally {
      dio.close();
    }
  }

  Future<void> _notify(AppUpdateRelease update) async {
    final box = AppStorage.mainBox;
    final notifications = ref.read(releaseNotificationsProvider);
    final shouldRequest = box.get(_permissionRequestedKey) != true;

    try {
      if (shouldRequest) {
        await box.put(_permissionRequestedKey, true);
      }

      final shown = await notifications.showAppUpdate(
        version: update.version,
        tag: update.tag,
        requestPermission: shouldRequest,
      );

      if (shown) {
        await box.put(_notifiedVersionKey, update.version);
      }
    } catch (_) {
      // A notification permission/plugin failure must not invalidate a check.
    }
  }
}
