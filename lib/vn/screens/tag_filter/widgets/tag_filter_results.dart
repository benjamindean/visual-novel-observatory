import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_empty_state.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vn_tag.dart';
import '../../../providers/vn_tags_providers.dart';
import '../../../widgets/filter_selectable_list_tile.dart';
import '../../filter/filter_picker_body.dart';

class TagFilterResults extends ConsumerWidget {
  const TagFilterResults({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.query,
    required this.selectedIds,
    required this.onToggle,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String query;
  final Set<String> selectedIds;
  final ValueChanged<VnTag> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(matchingTagsProvider(query));

    final displayTags = [
      ...results.where((tag) => selectedIds.contains(tag.id)),
      ...results.where((tag) => !selectedIds.contains(tag.id)),
    ];

    return FilterPickerBody(
      controller: controller,
      onChanged: onChanged,
      hintText: 'Search tags (e.g. Magic, Female Protagonist)...',
      emptyState: AppEmptyState(
        icon: Icons.tag_rounded,
        message: query.isEmpty
            ? 'No tags loaded'
            : 'No tags found matching "$query"',
      ),
      itemCount: displayTags.length,
      itemBuilder: (context, index) {
        final tag = displayTags[index];
        final isSelected = selectedIds.contains(tag.id);

        return FilterSelectableListTile(
          leading: Icon(
            Icons.tag_rounded,
            size: 18,
            color: isSelected
                ? context.colorScheme.onPrimaryContainer
                : context.appTextSecondary,
          ),
          title: tag.name,
          isSelected: isSelected,
          onTap: () => onToggle(tag),
        );
      },
    );
  }
}
