import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_bottom_sheet.dart';
import '../models/visual_novel.dart';
import 'vn_title_sheet_item.dart';

class VnTitlesSheet extends StatelessWidget {
  const VnTitlesSheet({super.key, required this.titles});

  final List<VnTitle> titles;

  @override
  Widget build(BuildContext context) {
    return AppListSheet(
      title: 'Titles',
      subtitle: titles.length == 1 ? '1 title' : '${titles.length} titles',
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount: titles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => VnTitleSheetItem(title: titles[index]),
      ),
    );
  }
}
