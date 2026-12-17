import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_toast.dart';
import '../../theme/app_theme.dart';
import '../models/vn_release.dart';
import '../providers/vn_release_reminder_provider.dart';
import '../services/vn_release_notifications.dart';
import '../utils/vn_release_reminder_date.dart';
import '../utils/vndb_date_display.dart';

class VnReleaseReminderButton extends ConsumerWidget {
  const VnReleaseReminderButton({
    super.key,
    required this.release,
    required this.vnId,
    this.iconColor,
  });

  final VnRelease release;
  final String vnId;
  final Color? iconColor;

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    DateTime? date,
    bool wasScheduled,
  ) async {
    try {
      final success = await ref
          .read(releaseReminderProvider(release.id).notifier)
          .toggle(release: release, vnId: vnId, date: date);

      if (!context.mounted) {
        return;
      }

      showAppToast(
        context,
        switch ((success, wasScheduled)) {
          (false, _) =>
            'Allow Observatory notifications in your device settings.',
          (true, true) => 'Release reminder removed.',
          (true, false) =>
            'Reminder set for ${formatVndbDate(release.released)}.',
        },
        isError: !success,
        icon: success && !wasScheduled
            ? Icons.notifications_active_rounded
            : Icons.notifications_none_rounded,
      );
    } catch (_) {
      if (context.mounted) {
        showAppToast(
          context,
          'Could not change the release reminder.',
          isError: true,
          icon: Icons.notifications_none_rounded,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = upcomingReleaseReminderDate(release.released);

    if (!VnReleaseNotifications.isSupported) {
      return const SizedBox.shrink();
    }

    final provider = releaseReminderProvider(release.id);
    final reminder = ref.watch(provider);
    final isScheduled = reminder.value == true;

    if (date == null && !isScheduled) {
      return const SizedBox.shrink();
    }

    return IconButton(
      tooltip: reminder.hasError
          ? 'Retry loading release reminder'
          : isScheduled
          ? 'Remove release reminder'
          : 'Remind me on release day',
      onPressed: reminder.isLoading
          ? null
          : () {
              HapticFeedback.lightImpact();

              if (reminder.hasError) {
                ref.invalidate(scheduledReleaseRemindersProvider);
                return;
              }

              _toggle(context, ref, date, isScheduled);
            },
      icon: Icon(
        isScheduled
            ? Icons.notifications_active_rounded
            : Icons.notifications_none_rounded,
        color: iconColor ?? (isScheduled ? context.appAccentTeal : null),
      ),
    );
  }
}
