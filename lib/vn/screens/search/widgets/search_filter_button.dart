import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../providers/vn_search_providers.dart';
import '../../filter/vn_filter_editor.dart';

class SearchFilterButton extends ConsumerWidget {
  const SearchFilterButton({super.key});

  void _open(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (_) => Consumer(
          builder: (context, ref, _) => VnFilterEditor(
            title: 'Advanced Filters',
            initial: ref.read(searchFiltersProvider),
            resetValue: defaultSearchFilters,
            allowRelevance: true,
            actionLabel: 'Apply Filters',
            actionIcon: Icons.check_rounded,
            onSubmit: (selection) {
              ref.read(searchFiltersProvider.notifier).apply(selection);
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(searchFiltersProvider) != defaultSearchFilters;

    if (!active) {
      return IconButton(
        tooltip: 'Advanced filters',
        icon: const Icon(Icons.tune_rounded),
        onPressed: () => _open(context),
      );
    }

    final compact =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(14) * 18;
    const icon = Icon(Icons.tune_rounded, size: 18);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InputChip(
        tooltip: 'Advanced filters',
        avatar: compact ? null : icon,
        label: compact ? icon : const Text('Filters'),
        selected: true,
        selectedColor: context.colorScheme.secondaryContainer,
        showCheckmark: false,
        onPressed: () => _open(context),
        deleteButtonTooltipMessage: 'Clear filters',
        deleteIcon: const Icon(Icons.close_rounded, size: 18),
        onDeleted: () {
          ref.read(searchFiltersProvider.notifier).apply(defaultSearchFilters);
        },
      ),
    );
  }
}
