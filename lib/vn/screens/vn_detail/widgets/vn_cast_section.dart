import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/detail_section_status.dart';
import '../../../widgets/detail_section_title.dart';
import 'character_preview_card.dart';
import 'characters_section.dart';

class VnCastSection extends ConsumerWidget {
  const VnCastSection({super.key, required this.vnId});

  final String vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = novelCastProvider(vnId);
    final cast = ref.watch(provider);
    final characters = cast.asData?.value;

    if (characters?.isEmpty == true) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: DetailSectionTitle('Characters'),
          ),
          if (characters != null)
            CharactersSection(characters: characters, vnId: vnId)
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: cast.hasError && !cast.isLoading
                  ? DetailSectionStatus.error(
                      message: 'Could not load characters.',
                      onRetry: () => ref.invalidate(provider),
                    )
                  // Reserve the carousel's height so loading a cast keeps the
                  // sections below it in place.
                  : SizedBox(
                      height: CharacterPreviewCard.heightFor(context),
                      child: const DetailSectionStatus.loading(
                        message: 'Loading characters',
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}
