import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/scrolling_tab_view.dart';
import '../../../models/vndb_label.dart';
import 'library_bottom_tab_bar.dart';
import 'library_empty_labels_view.dart';
import 'library_tab_view.dart';

class LibraryDataView extends StatelessWidget {
  const LibraryDataView({
    super.key,
    required this.activeLabels,
    this.onReorder,
  });

  final List<VndbLabel> activeLabels;
  final Future<void> Function(List<int>, int)? onReorder;

  @override
  Widget build(BuildContext context) {
    if (activeLabels.isEmpty) {
      return const LibraryEmptyLabelsView();
    }

    return ScrollingTabView(
      bottomBar: LibraryBottomTabBar(
        activeLabels: activeLabels,
        onReorder: onReorder,
      ),
      children: [
        for (final label in activeLabels) LibraryTabView(label: label),
      ],
    );
  }
}
