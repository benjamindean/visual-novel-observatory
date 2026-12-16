import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import 'character_fact.dart';
import 'character_fact_tile.dart';

class CharacterFactGrid extends StatelessWidget {
  const CharacterFactGrid({super.key, required this.facts});

  final List<CharacterFact> facts;

  @override
  Widget build(BuildContext context) {
    if (facts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minWidth = 8 * MediaQuery.textScalerOf(context).scale(12);
          final maxColumns = (constraints.maxWidth / minWidth).floor().clamp(
            1,
            3,
          );
          final rows = (facts.length / maxColumns).ceil();
          final columns = (facts.length / rows).ceil();

          if (columns == 1) {
            return Column(
              spacing: 12,
              children: [
                for (final fact in facts) CharacterFactTile(fact: fact),
              ],
            );
          }

          return Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 12,
            children: [
              for (final fact in facts)
                SizedBox(
                  width: constraints.maxWidth / columns,
                  child: Column(
                    spacing: 2,
                    children: [
                      Text(
                        fact.label,
                        textAlign: TextAlign.center,
                        style: context.theme.textTheme.labelSmall?.copyWith(
                          color: context.appTextSecondary,
                        ),
                      ),
                      Text(
                        fact.value,
                        textAlign: TextAlign.center,
                        style: context.theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
