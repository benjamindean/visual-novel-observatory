import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/vn_release.dart';
import '../services/vn_release_notifications.dart';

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
