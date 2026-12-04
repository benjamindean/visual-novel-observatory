import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../models/vn_character.dart';
import '../../../models/vn_screenshot.dart';
import '../../../widgets/character_portrait.dart';

class CharacterHeaderSection extends StatelessWidget {
  const CharacterHeaderSection({
    super.key,
    required this.character,
    required this.role,
    required this.shouldBlur,
  });

  final VnCharacter character;
  final String? role;
  final bool shouldBlur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final original = character.original;
    final role = this.role;
    final imageUrl = character.imageUrl;

    return Row(
      spacing: 16,
      children: [
        if (imageUrl != null)
          Material(
            color: context.appSurface,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: shouldBlur ? null : () => _openImage(context, imageUrl),
              child: CharacterPortrait(
                imageUrl: imageUrl,
                shouldBlur: shouldBlur,
                width: 104,
                height: 128,
              ),
            ),
          ),
        Expanded(
          child: Column(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                character.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (original != null &&
                  original.isNotEmpty &&
                  original != character.name)
                Text(
                  original,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: context.appTextSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              if (role != null)
                Text(
                  role,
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

  void _openImage(BuildContext context, String imageUrl) {
    context.push(
      '/gallery',
      extra: {
        'screenshots': [
          VnScreenshot(
            url: imageUrl,
            sexual: character.imageSexual,
            violence: character.imageViolence,
          ),
        ],
        'initialIndex': 0,
      },
    );
  }
}
