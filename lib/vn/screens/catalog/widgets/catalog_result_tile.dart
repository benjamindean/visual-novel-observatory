import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../settings/providers/settings_provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vn_character.dart';
import '../../../models/vn_tag.dart';
import '../../../models/vn_voice_actor.dart';
import '../../../models/vndb_catalog.dart';
import '../../../utils/vndb_content_sensitivity.dart';
import '../../../widgets/character_portrait.dart';

class CatalogResultTile extends ConsumerWidget {
  const CatalogResultTile({
    super.key,
    required this.kind,
    required this.entry,
    this.onOpen,
  });

  final CatalogKind kind;
  final CatalogEntry entry;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitle = entry.groupName ?? entry.original;
    final isCharacter = kind == CatalogKind.character;
    final blurPortrait =
        isCharacter &&
        ref.watch(
          settingsProvider.select(
            (settings) => isSensitiveVndbContent(
              sexual: entry.imageSexual,
              violence: entry.imageViolence,
              blurSexualContent: settings.blurSexualContent,
              blurViolentContent: settings.blurViolentContent,
            ),
          ),
        );

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: isCharacter
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CharacterPortrait(
                imageUrl: entry.imageUrl,
                shouldBlur: blurPortrait,
                width: 40,
                height: 48,
              ),
            )
          : null,
      title: Text(entry.name),
      subtitle: subtitle == null || subtitle == entry.name
          ? null
          : Text(subtitle, style: context.appTileSubtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        onOpen?.call();

        switch (kind) {
          case CatalogKind.character:
            context.push(
              '/character',
              extra: VnVoiceActorAssociation(
                character: VnCharacter(
                  id: entry.id,
                  name: entry.name,
                  original: entry.original,
                  imageUrl: entry.imageUrl,
                  imageSexual: entry.imageSexual,
                  imageViolence: entry.imageViolence,
                ),
              ),
            );
          case CatalogKind.tag:
            context.push(
              '/tag-list',
              extra: VnTag(
                id: entry.id,
                name: entry.name,
                category: entry.category,
              ),
            );
          case CatalogKind.trait || CatalogKind.staff || CatalogKind.producer:
            context.push('/catalog-profile', extra: (kind: kind, id: entry.id));
        }
      },
    );
  }
}
