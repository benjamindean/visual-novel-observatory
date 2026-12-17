import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../providers/vn_filter_providers.dart';
import 'filter_chip_row.dart';
import 'filter_release_date_range_tile.dart';
import 'filter_tags_tile.dart';

class FilterMainDetails extends StatelessWidget {
  const FilterMainDetails({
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
        Text('Play Time', style: labelStyle),
        const SizedBox(height: 8),
        FilterChipRow<int>(
          items: const {
            1: 'Very Short (<2h)',
            2: 'Short (2-10h)',
            3: 'Medium (10-30h)',
            4: 'Long (30-50h)',
            5: 'Very Long (>50h)',
          },
          selectedValues: filters.length,
          onSelected: (values) => onChanged(filters.copyWith(length: values)),
        ),
        const SizedBox(height: 16),
        Text('Development Status', style: labelStyle),
        const SizedBox(height: 8),
        FilterChipRow<int>(
          items: const {
            0: 'Finished',
            1: 'In Dev',
            2: 'Cancelled',
          },
          selectedValues: filters.devStatus,
          onSelected: (values) =>
              onChanged(filters.copyWith(devStatus: values)),
        ),
        const SizedBox(height: 16),
        Text('Release Date', style: labelStyle),
        const SizedBox(height: 8),
        FilterReleaseDateRangeTile(
          releasedFrom: filters.releasedFrom,
          releasedTo: filters.releasedTo,
          onChanged: (from, to) => onChanged(
            filters.copyWith(releasedFrom: () => from, releasedTo: () => to),
          ),
        ),
        const SizedBox(height: 16),
        Text('Tags', style: labelStyle),
        const SizedBox(height: 8),
        FilterTagsTile(
          selectedTags: filters.tags,
          onTagsChanged: (tags) =>
              onChanged(filters.selectTags(tags, exclude: false)),
        ),
        const SizedBox(height: 16),
        Text('Exclude Tags', style: labelStyle),
        const SizedBox(height: 8),
        FilterTagsTile(
          selectedTags: filters.excludedTags,
          onTagsChanged: (tags) =>
              onChanged(filters.selectTags(tags, exclude: true)),
        ),
      ],
    );
  }
}
