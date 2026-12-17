import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/manage_tabs_sheet.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vndb_label.dart';
import 'library_label_tab.dart';
import 'library_manage_tabs_sheet.dart';

class LibraryBottomTabBar extends StatelessWidget {
  const LibraryBottomTabBar({
    super.key,
    required this.activeLabels,
    this.onReorder,
  });

  final List<VndbLabel> activeLabels;
  final Future<void> Function(List<int>, int)? onReorder;

  Future<void> _reorder(BuildContext context) async {
    final selectedId = activeLabels[DefaultTabController.of(context).index].id;
    final order = await ManageTabsSheet.show<int>(
      context,
      builder: (_) => LibraryManageTabsSheet(labels: activeLabels),
    );

    if (order != null && context.mounted) {
      await onReorder?.call(order, selectedId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appSurface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: context.appTextPrimary.withValues(alpha: 0.08),
              width: 1.0,
            ),
          ),
        ),
        child: TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: context.appAccentTeal,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: context.appAccentTeal,
          unselectedLabelColor: context.appTextMuted,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          tabs: [
            for (final indexedLabel in activeLabels.indexed)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onLongPress: onReorder == null ? null : () => _reorder(context),
                child: LibraryLabelTab(
                  label: indexedLabel.$2,
                  index: indexedLabel.$1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
