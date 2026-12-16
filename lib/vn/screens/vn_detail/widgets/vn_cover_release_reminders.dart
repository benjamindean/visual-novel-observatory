import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../providers/vn_releases_providers.dart';
import '../../../services/vn_release_notifications.dart';
import '../../../widgets/vn_release_reminder_button.dart';
import 'vn_releases_sheet.dart';

class VnCoverReleaseReminders extends ConsumerWidget {
  const VnCoverReleaseReminders({super.key, required this.vnId});

  final String vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!VnReleaseNotifications.isSupported) {
      return const SizedBox.shrink();
    }

    final releases = ref.watch(vnUpcomingReleasesProvider(vnId)).value;

    if (releases == null || releases.isEmpty) {
      return const SizedBox.shrink();
    }

    return CircleAvatar(
      backgroundColor: Colors.black45,
      radius: 24,
      child: releases.length == 1
          ? VnReleaseReminderButton(
              release: releases.single,
              vnId: vnId,
              iconColor: Colors.white,
            )
          : IconButton(
              tooltip: 'Release reminders',
              color: Colors.white,
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () {
                HapticFeedback.lightImpact();
                showAppBottomSheet<void>(
                  context,
                  builder: (_) => VnReleasesSheet(
                    vnId: vnId,
                    releases: releases,
                    showReminders: true,
                  ),
                );
              },
            ),
    );
  }
}
