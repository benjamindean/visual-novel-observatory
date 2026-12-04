import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../providers/vn_filter_providers.dart';
import 'filter_chip_row.dart';
import 'filter_languages_tile.dart';
import 'filter_section_header.dart';
import 'filter_tags_tile.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FilterSectionHeader(title: 'Original Language'),
        FilterLanguagesTile(
          selectedLanguages: filters.originalLanguages,
          onLanguagesChanged: (languages) {
            onChanged(filters.copyWith(originalLanguages: languages));
          },
        ),
        const SizedBox(height: 20),
        const FilterSectionHeader(title: 'Release Type'),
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
        const SizedBox(height: 8),
        Material(
          color: context.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            title: const Text('Match the same release'),
            subtitle: const Text(
              'Language and platform must match one edition.',
            ),
            value: filters.matchSameRelease,
            onChanged: (value) => onChanged(
              filters.copyWith(matchSameRelease: value),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const FilterSectionHeader(title: 'Exclude Tags'),
        FilterTagsTile(
          selectedTags: filters.excludedTags,
          onTagsChanged: (tags) {
            onChanged(filters.copyWith(excludedTags: tags));
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
