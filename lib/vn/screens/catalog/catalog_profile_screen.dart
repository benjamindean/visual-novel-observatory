import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../models/vndb_catalog.dart';
import '../../providers/vndb_discovery_providers.dart';
import '../../widgets/links_section.dart';
import 'catalog_directory_screen.dart';
import 'widgets/catalog_page_view.dart';
import 'widgets/catalog_profile_summary.dart';

class CatalogProfileScreen extends ConsumerWidget {
  const CatalogProfileScreen({super.key, required this.target});

  final CatalogProfileId target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = catalogProfileProvider(target);
    final profile = ref.watch(provider);
    final entry = profile.asData?.value;

    return Scaffold(
      backgroundColor: context.appBackground,
      appBar: AppBar(title: Text(entry?.name ?? target.kind.label)),
      body: profile.when(
        skipLoadingOnReload: false,
        data: (entry) {
          if (entry == null) {
            return const Center(child: Text('Entry unavailable.'));
          }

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

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              CatalogProfileSummary(entry: entry),
              const SizedBox(height: 16),
              if (target.kind == CatalogKind.staff ||
                  target.kind == CatalogKind.producer)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    target.kind == CatalogKind.staff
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
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    target.kind == CatalogKind.trait
                        ? 'Browse characters'
                        : 'Voiced characters',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(
                    '/catalog',
                    extra: directoryTarget,
                  ),
                ),
              const SizedBox(height: 16),
              LinksSection(vnId: entry.id, extLinks: entry.links),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => CatalogLoadError(
          error: error,
          onRetry: () => ref.invalidate(provider),
        ),
      ),
    );
  }
}
