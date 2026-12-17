import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/content_bottom_padding.dart';
import '../../../theme/app_theme.dart';
import '../../../vn/services/vn_release_notifications.dart';
import '../../../vn/utils/vndb_date_display.dart';
import '../../../vn/widgets/vn_release_reminder_button.dart';

class ReleaseNotificationsList extends StatelessWidget {
  const ReleaseNotificationsList({super.key, required this.reminders});

  final List<ScheduledReleaseReminder> reminders;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.only(bottom: contentBottomPadding(context)),
      itemCount: reminders.length,
      itemBuilder: (context, index) {
        final (:release, :vnId) = reminders[index];

        return ListTile(
          contentPadding: const EdgeInsetsDirectional.fromSTEB(
            20,
            0,
            12,
            0,
          ),
          title: Text(release.title),
          subtitle: Text(
            formatVndbDate(release.released),
            style: context.appTileSubtitle,
          ),
          trailing: VnReleaseReminderButton(
            release: release,
            vnId: vnId,
          ),
        );
      },
    );
  }
}
