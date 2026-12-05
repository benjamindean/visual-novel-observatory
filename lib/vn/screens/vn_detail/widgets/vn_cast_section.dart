import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/detail_section_status.dart';
import '../../../widgets/detail_section_title.dart';
import 'characters_section.dart';

class VnCastSection extends ConsumerWidget {
  const VnCastSection({super.key, required this.vnId});

  final String vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = novelCastProvider(vnId);
    final cast = ref.watch(provider);
    final characters = cast.asData?.value;

    if (characters != null) {
      return characters.isEmpty
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: CharactersSection(characters: characters, vnId: vnId),
            );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const DetailSectionTitle('Characters'),
          if (cast.hasError && !cast.isLoading)
            DetailSectionStatus.error(
              message: 'Could not load characters.',
              onRetry: () => ref.invalidate(provider),
            )
          else
            const DetailSectionStatus.loading(message: 'Loading characters'),
        ],
      ),
    );
  }
}
