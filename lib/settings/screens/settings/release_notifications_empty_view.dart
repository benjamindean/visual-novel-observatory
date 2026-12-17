import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../vn/services/vn_release_notifications.dart';
import '../../../vn/utils/vn_release_reminder_date.dart';
import 'release_notifications_list.dart';

class ReleaseNotificationsEmptyView extends StatefulWidget {
  const ReleaseNotificationsEmptyView({super.key, required this.reminders});

  final List<ScheduledReleaseReminder> reminders;

  @override
  State<ReleaseNotificationsEmptyView> createState() =>
      _ReleaseNotificationsEmptyViewState();
}

class _ReleaseNotificationsEmptyViewState
    extends State<ReleaseNotificationsEmptyView> {
  bool _showDisabled = false;

  @override
  Widget build(BuildContext context) {
    final upcoming = widget.reminders.where(
      (item) => upcomingReleaseReminderDate(item.release.released) != null,
    );

    if (_showDisabled) {
      return ReleaseNotificationsList(reminders: upcoming.toList());
    }

    return Column(
      children: [
        const Expanded(
          child: AppEmptyState(
            icon: Icons.notifications_none_rounded,
            message: 'No release notifications scheduled',
          ),
        ),
        if (upcoming.isNotEmpty)
          SafeArea(
            top: false,
            child: TextButton(
              onPressed: () => setState(() => _showDisabled = true),
              child: const Text('Show disabled notifications'),
            ),
          ),
      ],
    );
  }
}
