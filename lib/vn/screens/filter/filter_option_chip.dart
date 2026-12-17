import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

class FilterOptionChip extends StatelessWidget {
  const FilterOptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.direction,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final IconData? direction;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? context.colorScheme.onPrimary
        : context.appTextPrimary;

    return ChoiceChip(
      label: direction == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label)),
                const SizedBox(width: 4),
                Icon(direction, size: 14, color: foreground),
              ],
            ),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: direction == null,
      backgroundColor: context.colorScheme.surfaceContainerHigh,
      selectedColor: context.appAccentTeal,
      checkmarkColor: context.colorScheme.onPrimary,
      labelStyle: TextStyle(
        color: foreground,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
