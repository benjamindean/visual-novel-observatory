import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../models/vn_character.dart';
import '../../../models/vn_tag.dart';
import '../../../models/vn_voice_actor.dart';
import '../../../models/vndb_catalog.dart';

class CatalogResultTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final subtitle = entry.groupName ?? entry.original;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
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
