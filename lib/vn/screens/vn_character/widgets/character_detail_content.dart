import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../../settings/providers/settings_provider.dart';
import '../../../models/vn_character.dart';
import '../../../models/vn_staff.dart';
import '../../../utils/vndb_content_sensitivity.dart';
import '../../../widgets/return_to_vn_button.dart';
import 'character_about_section.dart';
import 'character_appearances.dart';
import 'character_fact.dart';
import 'character_fact_grid.dart';
import 'character_header_section.dart';
import 'character_traits_section.dart';
import 'character_voice_actors.dart';

class CharacterDetailContent extends ConsumerWidget {
  const CharacterDetailContent({
    super.key,
    required this.character,
    required this.staff,
    required this.vnId,
  });

  final VnCharacter character;
  final VnStaff? staff;
  final String? vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(
      settingsProvider.select(
        (settings) => (
          blurSexual: settings.blurSexualContent,
          blurViolent: settings.blurViolentContent,
          spoilerLevel: settings.spoilerLevel,
        ),
      ),
    );
    final shouldBlur = shouldBlurVndbContent(
      sexual: character.imageSexual,
      violence: character.imageViolence,
      blurSexualContent: settings.blurSexual,
      blurViolentContent: settings.blurViolent,
    );
    final appearance = character.vns
        .where(
          (entry) =>
              entry.id == vnId && (entry.spoiler ?? 0) <= settings.spoilerLevel,
        )
        .firstOrNull;
    final role = appearance?.role;
    final facts = CharacterFact.fromCharacter(
      character: character,
      staff: staff,
    );
    final traits = character.traits
        .where(
          (trait) =>
              trait.spoiler <= settings.spoilerLevel &&
              (!settings.blurSexual || !trait.sexual),
        )
        .toList();
    final description = character.description?.trim() ?? '';
    final hasHeader =
        character.imageUrl != null ||
        role != null ||
        (character.original?.isNotEmpty == true &&
            character.original != character.name);

    // Keep expanded sections mounted as they move outside the viewport.
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        contentBottomPadding(context) + ReturnToVnButton.bottomInsetOf(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasHeader)
            CharacterHeaderSection(
              character: character,
              role: role == null ? null : VnCharacterVn.roleLabel(role),
              shouldBlur: shouldBlur,
            ),
          if (facts.isNotEmpty) ...[
            if (hasHeader) const SizedBox(height: 24),
            CharacterFactGrid(facts: facts),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 24),
            CharacterAboutSection(description: description),
          ],
          if (vnId case final String id)
            CharacterVoiceActors(vnId: id, characterId: character.id),
          if (traits.isNotEmpty) ...[
            const SizedBox(height: 24),
            CharacterTraitsSection(traits: traits),
          ],
          CharacterAppearances(characterId: character.id, currentVnId: vnId),
        ],
      ),
    );
  }
}
