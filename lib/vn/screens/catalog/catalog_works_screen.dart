import '../../../core/widgets/app_back_button.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../models/visual_novel.dart';
import '../../providers/vndb_discovery_providers.dart';
import '../../widgets/return_to_vn_button.dart';
import 'widgets/catalog_page_view.dart';

typedef CatalogWorksTarget = ({CatalogProfileId target, String title});

class CatalogWorksScreen extends ConsumerStatefulWidget {
  const CatalogWorksScreen({super.key, required this.request});

  final CatalogWorksTarget request;

  @override
  ConsumerState<CatalogWorksScreen> createState() => CatalogWorksScreenState();
}

class CatalogWorksScreenState extends ConsumerState<CatalogWorksScreen> {
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final provider = catalogWorksProvider((widget.request.target, _page));

    return Scaffold(
      backgroundColor: context.appBackground,
      floatingActionButton: const ReturnToVnButton(),
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          widget.request.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: CatalogPageView<VisualNovel>(
        result: ref.watch(provider),
        page: _page,
        floatingActionButtonHeight: ReturnToVnButton.bottomInsetOf(context),
        onPageChanged: (page) => setState(() => _page = page),
        onRetry: () => ref.invalidate(provider),
        emptyMessage: 'No visual novels match your content settings.',
        itemBuilder: (context, vn) => ListTile(
          title: Text(vn.title),
          subtitle: Text(vn.releaseYear, style: context.appTileSubtitle),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push('/detail', extra: vn),
        ),
      ),
    );
  }
}
