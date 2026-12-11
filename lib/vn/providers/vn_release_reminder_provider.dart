import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/vn_release.dart';
import '../services/vn_release_notifications.dart';

final releaseReminderProvider = AsyncNotifierProvider.autoDispose
    .family<ReleaseReminderNotifier, bool, String>(
      ReleaseReminderNotifier.new,
    );

class ReleaseReminderNotifier extends AsyncNotifier<bool> {
  ReleaseReminderNotifier(this.releaseId);

  final String releaseId;

  @override
  Future<bool> build() =>
      ref.watch(releaseNotificationsProvider).isScheduled(releaseId);

  Future<bool> toggle({
    required VnRelease release,
    required String vnId,
    required DateTime date,
  }) async {
    final current = state.asData;
    if (current == null) {
      return false;
    }

    final wasScheduled = current.value;
    final notifications = ref.read(releaseNotificationsProvider);

    state = const AsyncLoading();
    try {
      var isScheduled = false;
      if (wasScheduled) {
        await notifications.cancel(releaseId);
      } else {
        isScheduled = await notifications.schedule(
          release: release,
          vnId: vnId,
          date: date,
        );
      }

      if (ref.mounted) {
        state = AsyncData(isScheduled);
      }

      return wasScheduled || isScheduled;
    } catch (_) {
      if (ref.mounted) {
        state = AsyncData(wasScheduled);
      }

      rethrow;
    }
  }
}
