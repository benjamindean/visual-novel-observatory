import 'package:material_ui/material_ui.dart';

import '../../providers/vn_filter_providers.dart';
import 'filter_option_chip.dart';

class FilterSortRow extends StatelessWidget {
  const FilterSortRow({
    super.key,
    required this.sort,
    required this.onChanged,
    this.allowRelevance = false,
  });

  final VnSortState sort;
  final ValueChanged<VnSortState> onChanged;
  final bool allowRelevance;

  void _select(String field) {
    final descending = field == sort.field
        ? !sort.descending
        : field != 'title';

    onChanged(VnSortState(field: field, descending: descending));
  }

  @override
  Widget build(BuildContext context) {
    const fields = {
      'rating': 'Rating',
      'votecount': 'Votes',
      'released': 'Release Date',
      'title': 'Title',
    };
    final direction = sort.descending
        ? Icons.arrow_downward_rounded
        : Icons.arrow_upward_rounded;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        if (allowRelevance)
          FilterOptionChip(
            label: 'Auto',
            selected: sort == VnSortState.relevance,
            onSelected: (_) => onChanged(VnSortState.relevance),
          ),
        for (final entry in fields.entries)
          FilterOptionChip(
            label: entry.value,
            selected: sort.field == entry.key,
            direction: sort.field == entry.key ? direction : null,
            onSelected: (_) => _select(entry.key),
          ),
      ],
    );
  }
}
