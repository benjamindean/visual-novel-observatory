import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/vn_character.dart';
import '../../../models/vn_voice_actor.dart';
import '../../../models/vndb_catalog.dart';
import '../../../providers/vndb_discovery_providers.dart';
import 'catalog_page_view.dart';

class CatalogDirectoryResults extends ConsumerStatefulWidget {
  const CatalogDirectoryResults({
    super.key,
    required this.kind,
    required this.query,
    this.traitId,
    this.staffId,
  });

  final CatalogKind kind;
  final String query;
  final String? traitId;
  final String? staffId;

  @override
  ConsumerState<CatalogDirectoryResults> createState() =>
      CatalogDirectoryResultsState();
}

class CatalogDirectoryResultsState
    extends ConsumerState<CatalogDirectoryResults> {
  final _pageStarts = [1];

  void _open(CatalogEntry entry) {
    switch (widget.kind) {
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
          extra: {'tagId': entry.id, 'tagName': entry.name},
        );
      case CatalogKind.trait || CatalogKind.staff || CatalogKind.producer:
        context.push(
          '/catalog-profile',
          extra: (kind: widget.kind, id: entry.id),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = catalogDirectoryProvider((
      kind: widget.kind,
      query: widget.query,
      traitId: widget.traitId,
      staffId: widget.staffId,
      page: _pageStarts.last,
    ));
    final result = ref.watch(provider);

    return CatalogPageView<CatalogEntry>(
      result: result.whenData(
        (page) => (
          entries: page.entries,
          hasMore: page.nextPage != null,
        ),
      ),
      page: _pageStarts.length,
      onPageChanged: (page) => setState(() {
        if (page < _pageStarts.length) {
          _pageStarts.removeLast();
        } else if (result.asData?.value.nextPage case final int next) {
          _pageStarts.add(next);
        }
      }),
      onRetry: () => ref.invalidate(provider),
      itemBuilder: (context, entry) {
        final subtitle = entry.groupName ?? entry.original;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          title: Text(entry.name),
          subtitle: subtitle == null || subtitle == entry.name
              ? null
              : Text(subtitle),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _open(entry),
        );
      },
    );
  }
}
