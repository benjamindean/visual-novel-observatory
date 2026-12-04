import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/visual_novel.dart';
import '../../../providers/vndb_discovery_providers.dart';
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

    return ref
        .watch(provider)
        .when(
          skipLoadingOnReload: false,
          data: (novels) {
            if (novels.isEmpty) {
              return const SizedBox.shrink();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Text(
                  'Visual novels',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final novel in novels)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(novel.title!),
                    children: [
                      CharacterVoiceActors(
                        vnId: novel.id,
                        characterId: characterId,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Open visual novel'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(
                          '/detail',
                          extra: VisualNovel(id: novel.id, title: novel.title!),
                        ),
                      ),
                    ],
                  ),
              ],
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 16),
            child: LinearProgressIndicator(),
          ),
          error: (_, _) => TextButton(
            onPressed: () => ref.invalidate(provider),
            child: const Text('Retry visual novels'),
          ),
        );
  }
}
