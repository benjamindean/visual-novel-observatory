import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../settings/providers/settings_provider.dart';
import '../../../models/vn_character.dart';
import '../../../utils/vndb_content_sensitivity.dart';
import '../../../widgets/detail_section_title.dart';
import 'character_preview_card.dart';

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
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: DetailSectionTitle('Characters'),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: CharacterPreviewCard.heightFor(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            physics: const BouncingScrollPhysics(),
            itemCount: characters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final character = characters[index];

              return CharacterPreviewCard(
                key: ValueKey(character.id),
                character: character,
                vnId: vnId,
                shouldBlur: shouldBlurVndbContent(
                  sexual: character.imageSexual,
                  violence: character.imageViolence,
                  blurSexualContent: settings.blurSexual,
                  blurViolentContent: settings.blurViolent,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
