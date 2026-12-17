import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../providers/settings_provider.dart';
import 'settings_dropdown_tile.dart';

class ThemeTile extends ConsumerWidget {
  const ThemeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.theme.brightness == Brightness.dark;

    return SettingsDropdownTile<String>(
      title: 'App Theme',
      subtitle: 'Choose color scheme',
      value: ref.watch(
        settingsProvider.select((settings) => settings.themeName),
      ),
      onChanged: ref.read(settingsProvider.notifier).setThemeName,
      items: [
        for (final entry in AppTheme.themes.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final color in AppTheme.getThemeColors(entry.key, isDark))
                  Container(
                    margin: const EdgeInsetsDirectional.only(end: 4),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    entry.value,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
