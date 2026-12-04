import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/visual_novel.dart';

class VnCatalogActions extends StatelessWidget {
  const VnCatalogActions({super.key, required this.vn});

  final VisualNovel vn;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.badge_outlined),
          title: const Text('Staff credits'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push('/staff-credits', extra: vn.id),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.format_quote_rounded),
          title: const Text('Quotes'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push('/quotes', extra: vn.id),
        ),
      ],
    );
  }
}
