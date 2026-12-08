import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import 'character_fact.dart';
import 'character_fact_tile.dart';

class CharacterFactGrid extends StatelessWidget {
  const CharacterFactGrid({super.key, required this.facts});

  final List<CharacterFact> facts;

  @override
  Widget build(BuildContext context) {
    final border = BorderSide(color: context.theme.dividerColor);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: border, bottom: border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final fontScale = MediaQuery.textScalerOf(context).scale(13) / 13;
          final halfWidth = (constraints.maxWidth - gap) / 2;
          final width = halfWidth >= 126 * fontScale
              ? halfWidth
              : constraints.maxWidth;

          return Wrap(
            spacing: gap,
            runSpacing: 12,
            children: [
              for (final fact in facts)
                SizedBox(
                  width: width,
                  child: CharacterFactTile(fact: fact),
                ),
            ],
          );
        },
      ),
    );
  }
}
