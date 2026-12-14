import 'package:material_ui/material_ui.dart';

import 'filter_option_chip.dart';

class FilterChipRow<T> extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.items,
    required this.selectedValues,
    required this.onSelected,
  });

  final Map<T, String> items;
  final List<T> selectedValues;
  final ValueChanged<List<T>> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final entry in items.entries)
          FilterOptionChip(
            label: entry.value,
            selected: selectedValues.contains(entry.key),
            onSelected: (selected) => onSelected(
              selected
                  ? [...selectedValues, entry.key]
                  : selectedValues
                        .where((value) => value != entry.key)
                        .toList(),
            ),
          ),
      ],
    );
  }
}
