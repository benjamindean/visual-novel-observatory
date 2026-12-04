import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../providers/vndb_discovery_providers.dart';
import '../catalog/widgets/catalog_page_view.dart';
import 'vn_detail_screen.dart';

class RandomVnScreen extends ConsumerWidget {
  const RandomVnScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(randomNovelProvider)
        .when(
          skipLoadingOnReload: false,
          data: (vn) => VnDetailScreen(vn: vn),
          loading: () => Scaffold(
            backgroundColor: context.appBackground,
            appBar: AppBar(title: const Text('Random visual novel')),
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Scaffold(
            backgroundColor: context.appBackground,
            appBar: AppBar(title: const Text('Random visual novel')),
            body: CatalogLoadError(
              error: error,
              onRetry: () => ref.invalidate(randomNovelProvider),
            ),
          ),
        );
  }
}
