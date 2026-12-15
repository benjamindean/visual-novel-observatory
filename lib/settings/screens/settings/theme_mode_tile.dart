import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/settings_provider.dart';
import 'settings_dropdown_tile.dart';

class ThemeModeTile extends ConsumerWidget {
  const ThemeModeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const labels = {
      'system': 'Follow System',
      'light': 'Light',
      'dark': 'Dark',
    };

    return SettingsDropdownTile<String>(
      title: 'Theme Mode',
      subtitle: 'Light, Dark, or System mode',
      value: ref.watch(
        settingsProvider.select((settings) => settings.themeMode),
      ),
      onChanged: ref.read(settingsProvider.notifier).setThemeMode,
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
