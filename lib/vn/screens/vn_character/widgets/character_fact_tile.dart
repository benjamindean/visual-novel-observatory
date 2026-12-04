import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import 'character_fact.dart';

class CharacterFactTile extends StatelessWidget {
  const CharacterFactTile({super.key, required this.fact});

  final CharacterFact fact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      spacing: 10,
      children: [
        Icon(fact.icon, size: 18, color: context.appAccentTeal),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fact.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: context.appTextSecondary,
                ),
              ),
              Text(
                fact.value,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
