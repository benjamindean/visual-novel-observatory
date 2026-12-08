import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vndb_catalog.dart';
import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/links_section.dart';
import '../../../widgets/return_to_vn_button.dart';
import '../catalog_directory_screen.dart';
import 'catalog_profile_summary.dart';

class CatalogProfileContent extends StatelessWidget {
  const CatalogProfileContent({
    super.key,
    required this.target,
    required this.entry,
  });

  final CatalogProfileId target;
  final CatalogEntry entry;

  @override
  Widget build(BuildContext context) {
    final CatalogDirectoryTarget? directoryTarget = switch (target.kind) {
      CatalogKind.trait => (
        title: entry.name,
        traitId: entry.id,
        staffId: null,
      ),
      CatalogKind.staff => (
        title: 'Voiced characters',
        traitId: null,
        staffId: entry.id,
      ),
      _ => null,
    };
    final isStaff = target.kind == CatalogKind.staff;
    final showWorks = isStaff || target.kind == CatalogKind.producer;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        contentBottomPadding(context) + ReturnToVnButton.bottomInsetOf(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalogProfileSummary(entry: entry),
          if (showWorks || directoryTarget != null) ...[
            const SizedBox(height: 24),
            Material(
              color: context.appSurface,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  if (showWorks)
                    ListTile(
                      leading: Icon(
                        Icons.menu_book_outlined,
                        color: context.appAccentTeal,
                      ),
                      title: Text(
                        isStaff
                            ? 'Credited visual novels'
                            : 'Associated visual novels',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(
                        '/catalog-works',
                        extra: (target: target, title: entry.name),
                      ),
                    ),
                  if (directoryTarget != null)
                    ListTile(
                      leading: Icon(
                        isStaff
                            ? Icons.mic_none_rounded
                            : Icons.people_outline_rounded,
                        color: context.appAccentTeal,
                      ),
                      title: Text(
                        isStaff ? 'Voiced characters' : 'Browse characters',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          context.push('/catalog', extra: directoryTarget),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          LinksSection(vnId: entry.id, extLinks: entry.links),
        ],
      ),
    );
  }
}
