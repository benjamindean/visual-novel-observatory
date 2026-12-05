import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/vndb_catalog.dart';
import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/detail_section_status.dart';
import '../../catalog/widgets/catalog_profile_summary.dart';

class TagProfileHeader extends ConsumerWidget {
  const TagProfileHeader({super.key, required this.tagId});

  final String tagId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = catalogProfileProvider((kind: CatalogKind.tag, id: tagId));
    final profile = ref.watch(provider);
    final entry = profile.asData?.value;

    if (profile.hasValue && entry == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: entry != null
          ? CatalogProfileSummary(entry: entry)
          : profile.hasError
          ? DetailSectionStatus.error(
              message: 'Could not load tag details.',
              onRetry: () => ref.invalidate(provider),
            )
          : const DetailSectionStatus.loading(message: 'Loading tag details'),
    );
  }
}
