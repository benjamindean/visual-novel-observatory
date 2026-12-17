import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/content_bottom_padding.dart';
import '../../../theme/app_theme.dart';
import '../../../vn/constants/vndb_languages.dart';
import '../../../vn/providers/title_preference_provider.dart';
import '../../providers/settings_provider.dart';
import 'settings_card.dart';

class TitleSettingsCard extends ConsumerWidget {
  const TitleSettingsCard({super.key});

  static const _original = 'Original language';

  Future<void> _selectLanguage(
    BuildContext context,
    WidgetRef ref,
    String language,
  ) async {
    final languages = {'': _original, ...vndbLanguageLabels}.entries.toList();
    final selected = await showAppBottomSheet<String>(
      context,
      builder: (context) => AppListSheet(
        title: 'Preferred Title Language',
        child: ListView.builder(
          padding: EdgeInsets.only(bottom: contentBottomPadding(context)),
          itemCount: languages.length,
          itemBuilder: (context, index) {
            final entry = languages[index];
            final active = entry.key == language;

            return ListTile(
              title: Text(entry.value),
              selected: active,
              trailing: active ? const Icon(Icons.check_rounded) : null,
              onTap: () => Navigator.pop(context, entry.key),
            );
          },
        ),
      ),
    );

    if (context.mounted && selected != null && selected != language) {
      await ref.read(settingsProvider.notifier).setTitleLanguage(selected);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preference = ref.watch(titlePreferenceProvider);

    return SettingsCard(
      children: [
        ListTile(
          leading: const Icon(Icons.language_rounded),
          title: const Text('Preferred Title Language'),
          subtitle: Text(
            vndbLanguageById(preference.language)?.label ?? _original,
            style: context.appTileSubtitle,
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _selectLanguage(context, ref, preference.language),
        ),
        const Divider(height: 1),
        SwitchListTile(
          secondary: const Icon(Icons.translate_rounded),
          title: const Text('Romanize Titles'),
          subtitle: Text(
            'Use Latin script when available.',
            style: context.appTileSubtitle,
          ),
          value: preference.romanized,
          onChanged: ref.read(settingsProvider.notifier).setRomanizeTitles,
        ),
      ],
    );
  }
}
