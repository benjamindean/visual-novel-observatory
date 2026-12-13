import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../models/vn_release.dart';
import '../../../widgets/vn_release_reminder_button.dart';
import 'vn_release_tile.dart';

class VnReleasesSheet extends StatelessWidget {
  const VnReleasesSheet({
    super.key,
    required this.vnId,
    required this.releases,
    this.showReminders = false,
  });

  final String vnId;
  final List<VnRelease> releases;
  final bool showReminders;

  @override
  Widget build(BuildContext context) {
    return AppListSheet(
      title: showReminders ? 'Release reminders' : 'Releases',
      subtitle: releases.length == 1
          ? '1 release'
          : '${releases.length} releases',
      child: releases.isEmpty
          ? const AppEmptyState(
              icon: Icons.inventory_2_outlined,
              message: 'No releases listed.',
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                contentBottomPadding(context),
              ),
              itemCount: releases.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => VnReleaseTile(
                vnId: vnId,
                release: releases[index],
                trailing: showReminders
                    ? VnReleaseReminderButton(
                        release: releases[index],
                        vnId: vnId,
                      )
                    : null,
              ),
            ),
    );
  }
}
