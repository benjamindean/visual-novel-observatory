import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../settings/providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../models/vn_character.dart';
import '../models/vn_voice_actor.dart';
import '../utils/vndb_content_sensitivity.dart';
import 'character_avatar.dart';

class CharactersSection extends ConsumerWidget {
  const CharactersSection({
    super.key,
    required this.characters,
    required this.vnId,
  });

  final List<VnCharacter> characters;
  final String vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(
      settingsProvider.select(
        (settings) => (
          blurSexual: settings.blurSexualContent,
          blurViolent: settings.blurViolentContent,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Characters', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: characters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final character = characters[index];
              final role = character.roleLabelForVn(vnId);
              final shouldBlur = shouldBlurVndbContent(
                sexual: character.imageSexual,
                violence: character.imageViolence,
                blurSexualContent: settings.blurSexual,
                blurViolentContent: settings.blurViolent,
              );

              return SizedBox(
                width: 96,
                child: Material(
                  color: context.appSurface,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => context.push(
                      '/character',
                      extra: {
                        'association': VnVoiceActorAssociation(
                          character: character,
                        ),
                        'vnId': vnId,
                      },
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        spacing: 4,
                        children: [
                          CharacterAvatar(
                            imageUrl: character.imageUrl,
                            shouldBlur: shouldBlur,
                            size: 64,
                          ),
                          Text(
                            character.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                          if (role != null)
                            Text(
                              role,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: context.appTextSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
