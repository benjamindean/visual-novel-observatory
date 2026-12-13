import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../models/visual_novel.dart';
import '../../../models/vn_character.dart';
import '../../../providers/title_preference_provider.dart';
import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/detail_section_status.dart';
import '../../../widgets/detail_section_title.dart';
import 'character_voice_actors.dart';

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
    final titles = ref.watch(titlePreferenceProvider);
    final appearances = ref.watch(provider);
    final novels = appearances.asData?.value;

    if (novels?.isEmpty == true) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const DetailSectionTitle('Visual novels'),
          if (novels == null)
            if (appearances.hasError)
              DetailSectionStatus.error(
                message: 'Could not load visual novels.',
                onRetry: () => ref.invalidate(provider),
              )
            else
              const DetailSectionStatus.loading(
                message: 'Loading visual novels',
              )
          else
            Material(
              color: context.appSurface,
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  for (final novel in novels)
                    ExpansionTile(
                      key: ValueKey(novel.id),
                      shape: const Border(),
                      title: Text(titles.resolve(novel.title!, novel.titles)),
                      subtitle: novel.role == null
                          ? null
                          : Text(
                              VnCharacterVn.roleLabel(novel.role!),
                              style: context.appTileSubtitle,
                            ),
                      children: [
                        CharacterVoiceActors(
                          vnId: novel.id,
                          characterId: characterId,
                          isInAppearance: true,
                        ),
                        ListTile(
                          title: const Text('Open visual novel'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push(
                            '/detail',
                            extra: VisualNovel(
                              id: novel.id,
                              title: novel.title!,
                              titles: novel.titles,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
