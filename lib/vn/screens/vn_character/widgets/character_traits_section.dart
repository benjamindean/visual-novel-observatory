import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/vn_character.dart';
import '../../../models/vndb_catalog.dart';
import '../../../widgets/app_chip.dart';
import '../../../widgets/chip_overflow_wrap.dart';
import '../../../widgets/detail_section_title.dart';

class CharacterTraitsSection extends StatelessWidget {
  const CharacterTraitsSection({super.key, required this.traits});

  final List<VnCharacterTrait> traits;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        const DetailSectionTitle('Traits'),
        ChipOverflowWrap(
          initialLimit: 6,
          children: [
            for (final trait in traits)
              AppChip(
                label: [
                  if (trait.groupName case final String group) group,
                  trait.name,
                ].join(' \u2022 '),
                onTap: () => context.push(
                  '/catalog-profile',
                  extra: (kind: CatalogKind.trait, id: trait.id),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
