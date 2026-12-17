import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../vn/providers/vn_release_reminder_provider.dart';
import '../../../vn/services/vn_release_notifications.dart';
import 'release_notifications_empty_view.dart';
import 'release_notifications_list.dart';

class ReleaseNotificationsSheet extends ConsumerWidget {
  const ReleaseNotificationsSheet({super.key, required this.reminders});

  // Keep the original rows available to re-enable until this sheet closes.
  final List<ScheduledReleaseReminder> reminders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final empty = ref.watch(
      scheduledReleaseRemindersProvider.select(
        (pending) => pending.value?.isEmpty == true,
      ),
    );

    return AppListSheet(
      title: 'Release Notifications',
      child: empty
          ? ReleaseNotificationsEmptyView(reminders: reminders)
          : ReleaseNotificationsList(reminders: reminders),
    );
  }
}
