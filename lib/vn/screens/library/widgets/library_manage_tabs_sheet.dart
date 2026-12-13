import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/manage_tabs_sheet.dart';
import '../../../models/vndb_label.dart';

class LibraryManageTabsSheet extends StatelessWidget {
  const LibraryManageTabsSheet({super.key, required this.labels});

  final List<VndbLabel> labels;

  @override
  Widget build(BuildContext context) {
    return ManageTabsSheet<int>(
      tabs: {for (final label in labels) label.id: label.label ?? 'Library'},
    );
  }
}
