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
    final imageUrl = character.imageUrl;

    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (imageUrl != null)
          Center(
            child: Material(
              color: context.appSurface,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: shouldBlur ? null : () => _openImage(context, imageUrl),
                child: CharacterPortrait(
                  imageUrl: imageUrl,
                  shouldBlur: shouldBlur,
                  width: 128,
                  height: 156,
                ),
              ),
            ),
          ),
        if (original != null &&
            original.isNotEmpty &&
            original != character.name)
          Text(
            original,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: context.appTextSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        if (role case final String label)
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: context.appTextSecondary,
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
