import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../settings/providers/settings_provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vn_character.dart';
import '../../../models/vn_screenshot.dart';
import '../../../utils/vndb_content_sensitivity.dart';
import '../../../widgets/character_portrait.dart';

class CharacterProfilePortrait extends ConsumerWidget {
  const CharacterProfilePortrait({super.key, required this.character});

  final VnCharacter character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageUrl = character.imageUrl!;
    final shouldBlur = ref.watch(
      settingsProvider.select(
        (settings) => shouldBlurVndbContent(
          sexual: character.imageSexual,
          violence: character.imageViolence,
          blurSexualContent: settings.blurSexualContent,
          blurViolentContent: settings.blurViolentContent,
        ),
      ),
    );

    return Semantics(
      image: true,
      label: shouldBlur ? 'Hidden portrait' : 'Portrait of ${character.name}',
      child: Material(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: shouldBlur ? null : () => _openImage(context, imageUrl),
          child: CharacterPortrait(
            imageUrl: imageUrl,
            shouldBlur: shouldBlur,
            width: CharacterPortrait.profileWidth,
            height: 176,
          ),
        ),
      ),
    );
  }

  void _openImage(BuildContext context, String imageUrl) {
    context.push(
      '/gallery',
      extra: {
        'screenshots': [
          VnScreenshot(
            url: imageUrl,
            dims: character.imageDims ?? const [],
            sexual: character.imageSexual,
            violence: character.imageViolence,
          ),
        ],
        'initialIndex': 0,
      },
    );
  }
}
