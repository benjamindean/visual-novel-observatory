import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../catalog/catalog_profile_screen.dart';
import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/detail_section_status.dart';
import '../../../widgets/detail_section_title.dart';
import '../../../widgets/spoiler_text.dart';

class CharacterVoiceActors extends ConsumerWidget {
  const CharacterVoiceActors({
    super.key,
    required this.vnId,
    required this.characterId,
    this.isInAppearance = false,
  });

  final String vnId;
  final String characterId;
  final bool isInAppearance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = novelCreditsProvider(vnId);
    final credits = ref.watch(provider);
    final voices = credits.asData?.value.voices.where(
      (credit) => credit.character.id == characterId && credit.staff != null,
    );

    if (voices?.isEmpty == true) {
      return const SizedBox.shrink();
    }

    final content = Column(
      children: [
        if (voices == null)
          if (credits.hasError)
            DetailSectionStatus.error(
              message: 'Could not load voice actors.',
              onRetry: () => ref.invalidate(provider),
            )
          else
            const DetailSectionStatus.loading(message: 'Loading voice actors')
        else
          for (final voice in voices)
            ListTile(
              leading: Icon(
                Icons.mic_none_rounded,
                color: context.appAccentTeal,
              ),
              title: Text(voice.staff!.name),
              subtitle: voice.note == null
                  ? null
                  : SpoilerText(
                      text: voice.note!,
                      style: context.appTileSubtitle,
                    ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(
                '/catalog-profile',
                extra: VoiceActorProfileTarget(voice.staff!.id),
              ),
            ),
      ],
    );

    if (isInAppearance) {
      return content;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const DetailSectionTitle('Voice actors'),
          if (voices == null)
            content
          else
            Material(
              color: context.appSurface,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: content,
            ),
        ],
      ),
    );
  }
}
