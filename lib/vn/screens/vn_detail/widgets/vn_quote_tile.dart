import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../models/vndb_catalog.dart';
import '../../../utils/vndb_character_name.dart';
import '../../../widgets/spoiler_text.dart';

class VnQuoteTile extends StatelessWidget {
  const VnQuoteTile({super.key, required this.quote});

  final VnQuote quote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SpoilerText(
                text: quote.quote,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
              Text(
                [
                  if (quote.character?.name case final String name
                      when hasNamedCharacter(name))
                    name,
                  'Score ${quote.score}',
                ].join(' • '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: context.appTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
