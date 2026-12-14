import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/app_storage.dart';
import '../models/vn_release.dart';
import '../services/vn_release_notifications.dart';

final reminderTimingProvider =
    NotifierProvider<ReminderTimingNotifier, ReminderTiming>(
      ReminderTimingNotifier.new,
    );

class ReminderTimingNotifier extends Notifier<ReminderTiming> {
  static const _timeKey = 'release_reminder_minutes';
  static const _beforeKey = 'release_reminder_day_before';

  @override
  ReminderTiming build() {
    final box = AppStorage.mainBox;

    return (
      minutes: box.get(_timeKey) as int? ?? defaultReminderTiming.minutes,
      dayBefore:
          box.get(_beforeKey) as bool? ?? defaultReminderTiming.dayBefore,
    );
  }

  Future<void> save(ReminderTiming timing) async {
    if (timing == state) {
      return;
    }

    final notifications = ref.read(releaseNotificationsProvider);
    final previous = state;
    // A time change can cancel alerts. Keep them available for rollback.
    final reminders = await notifications.scheduledReminders();

    try {
      await notifications.reschedule(timing, reminders);
      await AppStorage.mainBox.putAll({
        _timeKey: timing.minutes,
        _beforeKey: timing.dayBefore,
      });
      if (ref.mounted) {
        state = timing;
      }
    } catch (_) {
      await notifications.reschedule(previous, reminders);
      rethrow;
    } finally {
      if (ref.mounted) {
        ref.invalidate(scheduledReleaseRemindersProvider);
      }
    }
  }
}

final scheduledReleaseRemindersProvider =
    FutureProvider.autoDispose<List<ScheduledReleaseReminder>>((ref) {
      if (!VnReleaseNotifications.isSupported) {
        return const [];
      }

      final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);

      ref.onDispose(lifecycle.dispose);
      return ref.watch(releaseNotificationsProvider).scheduledReminders();
    }, retry: (_, _) => null);

final releaseReminderProvider = AsyncNotifierProvider.autoDispose
    .family<ReleaseReminderNotifier, bool, String>(
      ReleaseReminderNotifier.new,
      retry: (_, _) => null,
    );

class ReleaseReminderNotifier extends AsyncNotifier<bool> {
  ReleaseReminderNotifier(this.releaseId);

  final String releaseId;

  @override
  Future<bool> build() => ref.watch(
    scheduledReleaseRemindersProvider.selectAsync(
      (reminders) => reminders.any((item) => item.release.id == releaseId),
    ),
  );

  Future<bool> toggle({
    required VnRelease release,
    required String vnId,
    required DateTime? date,
  }) async {
    final current = state.asData;
    if (current == null) {
      return false;
    }

    final wasScheduled = current.value;
    final notifications = ref.read(releaseNotificationsProvider);
    final link = ref.keepAlive();

    state = const AsyncLoading();
    try {
      var isScheduled = false;
      if (wasScheduled) {
        await notifications.cancel(releaseId);
      } else if (date != null) {
        isScheduled = await notifications.schedule(
          release: release,
          vnId: vnId,
          date: date,
          timing: ref.read(reminderTimingProvider),
        );
      }

      if (ref.mounted) {
        state = AsyncData(isScheduled);
        if (wasScheduled || isScheduled) {
          ref.invalidate(scheduledReleaseRemindersProvider);
        }
      }

      return wasScheduled || isScheduled;
    } catch (_) {
      if (ref.mounted) {
        state = AsyncData(wasScheduled);
      }

      rethrow;
    } finally {
      link.close();
    }
  }
}
