import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../models/visual_novel.dart';
import '../../../models/vn_character.dart';
import '../../../providers/title_preference_provider.dart';
import 'character_voice_actors.dart';

class CharacterAppearanceTile extends ConsumerWidget {
  const CharacterAppearanceTile({
    super.key,
    required this.novel,
    required this.characterId,
    required this.isFirst,
    required this.isLast,
  });

  final VnCharacterVn novel;
  final String characterId;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titles = ref.watch(titlePreferenceProvider);
    const radius = Radius.circular(12);

    return Material(
      color: context.appSurface,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.vertical(
        top: isFirst ? radius : Radius.zero,
        bottom: isLast ? radius : Radius.zero,
      ),
      child: ExpansionTile(
        key: PageStorageKey(novel.id),
        shape: const Border(),
        title: Text(titles.resolve(novel.title!, novel.titles)),
        subtitle: novel.role == null
            ? null
            : Text(
                VnCharacterVn.roleLabel(novel.role!),
                style: context.appTileSubtitle,
              ),
        children: [
          CharacterVoiceActors(
            vnId: novel.id,
            characterId: characterId,
            isInAppearance: true,
          ),
          ListTile(
            title: const Text('Open visual novel'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(
              '/detail',
              extra: VisualNovel(
                id: novel.id,
                title: novel.title!,
                titles: novel.titles,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
