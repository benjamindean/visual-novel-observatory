import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/content_bottom_padding.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../theme/app_theme.dart';
import '../../constants/vndb_languages.dart';
import '../../models/vndb_catalog.dart';
import '../../providers/vndb_discovery_providers.dart';
import '../../widgets/spoiler_text.dart';
import '../catalog/widgets/catalog_page_view.dart';

const _roleLabels = {
  'scenario': 'Scenario',
  'director': 'Director',
  'chardesign': 'Character design',
  'art': 'Art',
  'music': 'Music',
  'songs': 'Vocals',
  'translator': 'Translation',
  'editor': 'Editing',
  'qa': 'Quality assurance',
  'staff': 'Staff',
};

class VnStaffCreditsList extends ConsumerWidget {
  const VnStaffCreditsList({super.key, required this.vnId});

  final String vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = novelCreditsProvider(vnId);

    return ref
        .watch(provider)
        .when(
          data: (credits) {
            if (credits.staff.isEmpty) {
              return const AppEmptyState(
                icon: Icons.people_outline_rounded,
                message: 'No staff credits listed.',
              );
            }

            final editions = {
              for (final edition in credits.editions) edition.eid: edition,
            };
            final groups = <int?, List<VnCredit>>{};

            for (final credit in credits.staff) {
              (groups[credit.eid] ??= []).add(credit);
            }

            final ids = groups.keys.toList()
              ..sort((a, b) => (a ?? -1).compareTo(b ?? -1));

            return SingleChildScrollView(
              padding: EdgeInsets.only(bottom: contentBottomPadding(context)),
              child: Column(
                children: ids.indexed.map((entry) {
                  final (index, id) = entry;
                  final edition = editions[id];
                  final language = edition?.lang;

                  return ExpansionTile(
                    key: ValueKey(id),
                    title: Text(
                      id == null
                          ? 'Original credits'
                          : edition?.name ?? 'Edition $id',
                    ),
                    initiallyExpanded: index == 0,
                    subtitle: language == null
                        ? null
                        : Text(
                            vndbLanguageById(language)?.label ?? language,
                            style: context.appTileSubtitle,
                          ),
                    children: [
                      for (final credit in groups[id]!)
                        ListTile(
                          title: Text(credit.person.name),
                          subtitle: SpoilerText(
                            style: context.appTileSubtitle,
                            text: [
                              _roleLabels[credit.role] ?? credit.role,
                              if (credit.note case final String note
                                  when note.isNotEmpty)
                                note,
                            ].join(' • '),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push(
                            '/catalog-profile',
                            extra: (
                              kind: CatalogKind.staff,
                              id: credit.person.id,
                            ),
                          ),
                        ),
                    ],
                  );
                }).toList(),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => CatalogLoadError(
            error: error,
            onRetry: () => ref.invalidate(provider),
          ),
        );
  }
}
