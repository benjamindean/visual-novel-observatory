import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../providers/vn_filter_providers.dart';
import 'filter_chip_row.dart';
import 'filter_languages_tile.dart';
import 'filter_platforms_tile.dart';

class FilterDiscoveryOptions extends StatelessWidget {
  const FilterDiscoveryOptions({
    super.key,
    required this.filters,
    required this.onChanged,
  });

  final VnFilterState filters;
  final ValueChanged<VnFilterState> onChanged;

  @override
  Widget build(BuildContext context) {
    final labelStyle = context.theme.textTheme.labelLarge?.copyWith(
      color: context.appTextSecondary,
      fontWeight: FontWeight.w700,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Language', style: labelStyle),
        const SizedBox(height: 8),
        FilterLanguagesTile(
          selectedLanguages: filters.lang,
          onLanguagesChanged: (languages) {
            onChanged(filters.copyWith(lang: languages));
          },
        ),
        const SizedBox(height: 16),
        Text('Platform', style: labelStyle),
        const SizedBox(height: 8),
        FilterPlatformsTile(
          selectedPlatforms: filters.platform,
          onPlatformsChanged: (platforms) {
            onChanged(filters.copyWith(platform: platforms));
          },
        ),
        const SizedBox(height: 16),
        Text('Original Language', style: labelStyle),
        const SizedBox(height: 8),
        FilterLanguagesTile(
          selectedLanguages: filters.originalLanguages,
          onLanguagesChanged: (languages) {
            onChanged(filters.copyWith(originalLanguages: languages));
          },
        ),
        const SizedBox(height: 16),
        Text('Release Type', style: labelStyle),
        const SizedBox(height: 8),
        FilterChipRow<String>(
          items: const {
            'complete': 'Complete',
            'partial': 'Partial',
            'trial': 'Trial',
          },
          selectedValues: filters.releaseTypes,
          onSelected: (types) => onChanged(
            filters.copyWith(releaseTypes: types),
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: context.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            title: const Text('Match the same release'),
            subtitle: Text(
              'Match release language, platform and type together.',
              style: context.appTileSubtitle,
            ),
            value: filters.matchSameRelease,
            onChanged: (value) => onChanged(
              filters.copyWith(matchSameRelease: value),
            ),
          ),
        ),
      ],
    );
  }
}
