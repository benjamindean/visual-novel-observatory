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
            actionLabel: 'Save',
            actionIcon: Icons.check_rounded,
            onSubmit: (selection) {
              if (ModalRoute.of(context)?.isCurrent != true) {
                return;
              }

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
    final count = ref.watch(searchFilterCountProvider);
    final colors = context.colorScheme;

    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      backgroundColor: colors.primary,
      textColor: colors.onPrimary,
      child: Material(
        color: colors.surfaceContainerHigh,
        shape: const CircleBorder(),
        elevation: 4,
        shadowColor: colors.shadow.withValues(alpha: 0.3),
        child: IconButton(
          tooltip: 'Advanced filters',
          icon: const Icon(Icons.tune_rounded),
          color: colors.primary,
          style: IconButton.styleFrom(fixedSize: const Size.square(56)),
          onPressed: () => _open(context),
        ),
      ),
    );
  }
}
