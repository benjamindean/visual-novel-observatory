import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/vndb_catalog.dart';
import '../../../providers/vndb_discovery_providers.dart';
import '../../catalog/widgets/catalog_profile_summary.dart';

class TagProfileHeader extends ConsumerWidget {
  const TagProfileHeader({super.key, required this.tagId});

  final String tagId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = catalogProfileProvider((kind: CatalogKind.tag, id: tagId));

    return ref
        .watch(provider)
        .when(
          skipLoadingOnReload: false,
          data: (entry) => entry == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: CatalogProfileSummary(entry: entry),
                ),
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => TextButton(
            onPressed: () => ref.invalidate(provider),
            child: const Text('Retry tag details'),
          ),
        );
  }
}
