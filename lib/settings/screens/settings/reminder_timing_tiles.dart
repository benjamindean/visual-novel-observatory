import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_toast.dart';
import '../../../theme/app_theme.dart';
import '../../../vn/providers/vn_release_reminder_provider.dart';
import '../../../vn/services/vn_release_notifications.dart';

class ReminderTimingTiles extends ConsumerStatefulWidget {
  const ReminderTimingTiles({super.key});

  @override
  ConsumerState<ReminderTimingTiles> createState() =>
      ReminderTimingTilesState();
}

class ReminderTimingTilesState extends ConsumerState<ReminderTimingTiles> {
  bool _saving = false;

  Future<void> _save(ReminderTiming timing) async {
    setState(() => _saving = true);
    try {
      await ref.read(reminderTimingProvider.notifier).save(timing);
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          'Could not update release reminders.',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final timing = ref.watch(reminderTimingProvider);
    final time = TimeOfDay(
      hour: timing.minutes ~/ 60,
      minute: timing.minutes % 60,
    );

    return Column(
      children: [
        ListTile(
          enabled: !_saving,
          leading: const Icon(Icons.schedule_rounded),
          title: const Text('Notification Time'),
          subtitle: Text(time.format(context), style: context.appTileSubtitle),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: time,
            );

            if (mounted && picked != null) {
              await _save((
                minutes: picked.hour * 60 + picked.minute,
                dayBefore: timing.dayBefore,
              ));
            }
          },
        ),
        const Divider(height: 1),
        SwitchListTile(
          secondary: const Icon(Icons.event_outlined),
          title: const Text('Notify One Day Before'),
          subtitle: Text(
            'Also send a reminder the day before release.',
            style: context.appTileSubtitle,
          ),
          value: timing.dayBefore,
          onChanged: _saving
              ? null
              : (value) => _save((minutes: timing.minutes, dayBefore: value)),
        ),
      ],
    );
  }
}
