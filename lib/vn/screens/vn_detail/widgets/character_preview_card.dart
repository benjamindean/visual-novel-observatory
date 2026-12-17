import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../models/vn_character.dart';
import '../../../models/vn_voice_actor.dart';
import '../../../widgets/character_portrait.dart';

class CharacterPreviewCard extends StatelessWidget {
  const CharacterPreviewCard({
    super.key,
    required this.character,
    required this.vnId,
    required this.shouldBlur,
  });

  final VnCharacter character;
  final String vnId;
  final bool shouldBlur;

  static const _portraitSize = CharacterPortrait.profileWidth;
  static const _nameFontSize = 13.0;
  static const _roleFontSize = 11.0;
  static const _lineHeight = 1.25;

  static double _textHeight(BuildContext context, double fontSize) {
    return (MediaQuery.textScalerOf(context).scale(fontSize) * _lineHeight)
        .ceilToDouble();
  }

  static double heightFor(BuildContext context) {
    return _portraitSize +
        _textHeight(context, _nameFontSize) * 2 +
        _textHeight(context, _roleFontSize) +
        22;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = character.roleLabelForVn(vnId);

    return SizedBox(
      width: _portraitSize,
      child: Material(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(
            '/character',
            extra: {
              'association': VnVoiceActorAssociation(character: character),
              'vnId': vnId,
            },
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CharacterPortrait(
                imageUrl: character.imageUrl,
                shouldBlur: shouldBlur,
                width: _portraitSize,
                height: _portraitSize,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    SizedBox(
                      height: _textHeight(context, _nameFontSize) * 2,
                      child: Text(
                        character.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: _nameFontSize,
                          height: _lineHeight,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (role != null)
                      SizedBox(
                        height: _textHeight(context, _roleFontSize),
                        child: Text(
                          role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: _roleFontSize,
                            height: _lineHeight,
                            color: context.appTextSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
