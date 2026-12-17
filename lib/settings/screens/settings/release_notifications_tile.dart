import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../theme/app_theme.dart';
import '../../../vn/providers/vn_release_reminder_provider.dart';
import 'release_notifications_sheet.dart';

class ReleaseNotificationsTile extends ConsumerWidget {
  const ReleaseNotificationsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(scheduledReleaseRemindersProvider);
    final reminders = pending.value ?? const [];
    final enabled = !pending.hasError && reminders.isNotEmpty;

    return ListTile(
      enabled: enabled,
      leading: const Icon(Icons.notifications_none_rounded),
      title: const Text('Manage Release Notifications'),
      subtitle: pending.hasError
          ? Text(
              'Could not load release notifications.',
              style: context.appTileSubtitle,
            )
          : null,
      trailing: pending.hasError
          ? IconButton(
              tooltip: 'Retry loading notifications',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () =>
                  ref.invalidate(scheduledReleaseRemindersProvider),
            )
          : const Icon(Icons.chevron_right_rounded),
      onTap: enabled
          ? () => showAppBottomSheet<void>(
              context,
              builder: (_) => ReleaseNotificationsSheet(reminders: reminders),
            )
          : null,
    );
  }
}
