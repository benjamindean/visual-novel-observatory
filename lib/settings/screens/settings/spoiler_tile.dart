import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/settings_provider.dart';
import 'settings_dropdown_tile.dart';

class SpoilerTile extends ConsumerWidget {
  const SpoilerTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const labels = {
      0: 'Hide Spoilers',
      1: 'Show Minor Spoilers',
      2: 'Show All Spoilers',
    };

    return SettingsDropdownTile<int>(
      title: 'Spoiler Filter',
      subtitle: 'Default spoiler level for tags',
      value: ref.watch(
        settingsProvider.select((settings) => settings.spoilerLevel),
      ),
      onChanged: ref.read(settingsProvider.notifier).setSpoilerLevel,
      items: [
        for (final entry in labels.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Text(entry.value, style: const TextStyle(fontSize: 14)),
          ),
      ],
    );
  }
}
