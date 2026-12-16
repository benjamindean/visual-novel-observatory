import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/detail_section_status.dart';
import '../../../widgets/detail_section_title.dart';
import 'character_appearance_tile.dart';

class CharacterAppearances extends ConsumerWidget {
  const CharacterAppearances({
    super.key,
    required this.characterId,
    required this.currentVnId,
  });

  final String characterId;
  final String? currentVnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = visibleCharacterAppearancesProvider(
      (characterId, currentVnId),
    );
    final appearances = ref.watch(provider);
    final novels = appearances.asData?.value;

    if (novels?.isEmpty == true) {
      return const SliverToBoxAdapter();
    }

    return SliverMainAxisGroup(
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 24, bottom: 12),
            child: DetailSectionTitle('Visual novels'),
          ),
        ),
        if (novels == null)
          SliverToBoxAdapter(
            child: appearances.hasError
                ? DetailSectionStatus.error(
                    message: 'Could not load visual novels.',
                    onRetry: () => ref.invalidate(provider),
                  )
                : const DetailSectionStatus.loading(
                    message: 'Loading visual novels',
                  ),
          )
        else
          SliverList.builder(
            itemCount: novels.length,
            itemBuilder: (context, index) => CharacterAppearanceTile(
              novel: novels[index],
              characterId: characterId,
              isFirst: index == 0,
              isLast: index == novels.length - 1,
            ),
          ),
      ],
    );
  }
}
