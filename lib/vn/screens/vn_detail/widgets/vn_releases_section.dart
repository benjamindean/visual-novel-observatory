import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/vn_releases_providers.dart';
import '../../../widgets/detail_section_status.dart';
import 'vn_releases_content.dart';

class VnReleasesSection extends ConsumerWidget {
  const VnReleasesSection({
    super.key,
    required this.vnId,
  });

  final String vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = vnReleasesProvider(vnId);
    final releases = ref.watch(provider);

    return releases.when(
      skipLoadingOnRefresh: false,
      data: (releases) => VnReleasesContent(vnId: vnId, releases: releases),
      loading: () => const Padding(
        padding: EdgeInsets.only(bottom: 24),
        child: DetailSectionStatus.loading(message: 'Loading releases'),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: DetailSectionStatus.error(
          message: 'Could not load releases.',
          onRetry: () => ref.invalidate(provider),
        ),
      ),
    );
  }
}
