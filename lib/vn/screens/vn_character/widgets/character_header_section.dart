import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../settings/providers/settings_provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vn_character.dart';
import '../../../models/vn_staff.dart';
import '../../../widgets/character_portrait.dart';
import 'character_fact.dart';
import 'character_fact_grid.dart';
import 'character_fact_tile.dart';
import 'character_profile_portrait.dart';

class CharacterHeaderSection extends ConsumerWidget {
  const CharacterHeaderSection({
    super.key,
    required this.character,
    required this.vnId,
    required this.staff,
  });

  final VnCharacter character;
  final String? vnId;
  final VnStaff? staff;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spoilerLevel = ref.watch(
      settingsProvider.select((settings) => settings.spoilerLevel),
    );
    final role = character.vns
        .where(
          (entry) => entry.id == vnId && (entry.spoiler ?? 0) <= spoilerLevel,
        )
        .firstOrNull
        ?.role;
    final original = character.original?.trim();
    final hasOriginal =
        original != null && original.isNotEmpty && original != character.name;
    final facts = CharacterFact.fromCharacter(
      character: character,
      staff: staff,
    );
    final portrait = character.imageUrl == null
        ? null
        : CharacterProfilePortrait(character: character);

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final available =
            constraints.maxWidth - CharacterPortrait.profileWidth - gap;
        final sideBySide = portrait != null && available >= 128;
        final fitFacts =
            sideBySide &&
            available >= 10 * MediaQuery.textScalerOf(context).scale(13);
        // Keep the remaining facts together instead of leaving a single cell.
        final inlineCount = fitFacts ? (facts.length == 4 ? 2 : 3) : 0;
        final details = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasOriginal)
              Text(
                original,
                style: context.theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (role != null)
              Text(
                VnCharacterVn.roleLabel(role),
                style: context.theme.textTheme.labelLarge?.copyWith(
                  color: context.appAccentTeal,
                ),
              ),
            for (final fact in facts.take(inlineCount))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: CharacterFactTile(fact: fact),
              ),
          ],
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            if (sideBySide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: gap,
                children: [
                  portrait,
                  Expanded(child: details),
                ],
              )
            else ...[
              ?portrait,
              if (hasOriginal || role != null) details,
            ],
            if (facts.length > inlineCount)
              CharacterFactGrid(facts: facts.skip(inlineCount).toList()),
          ],
        );
      },
    );
  }
}
