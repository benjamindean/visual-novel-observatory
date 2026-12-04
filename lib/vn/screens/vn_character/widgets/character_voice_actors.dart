import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/vndb_catalog.dart';
import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/spoiler_text.dart';

class CharacterVoiceActors extends ConsumerWidget {
  const CharacterVoiceActors({
    super.key,
    required this.vnId,
    required this.characterId,
  });

  final String vnId;
  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = novelCreditsProvider(vnId);

    return ref
        .watch(provider)
        .when(
          data: (credits) {
            final voices = credits.voices.where(
              (credit) =>
                  credit.character.id == characterId && credit.staff != null,
            );

            if (voices.isEmpty) {
              return const SizedBox.shrink();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Voice actors',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final voice in voices)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(voice.staff!.name),
                    subtitle: voice.note == null
                        ? null
                        : SpoilerText(text: voice.note!),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(
                      '/catalog-profile',
                      extra: (kind: CatalogKind.staff, id: voice.staff!.id),
                    ),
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
            child: const Text('Retry voice actors'),
          ),
        );
  }
}
