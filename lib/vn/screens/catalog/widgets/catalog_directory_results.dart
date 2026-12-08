import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/vndb_catalog.dart';
import '../../../providers/vndb_discovery_providers.dart';
import 'catalog_page_view.dart';
import 'catalog_result_tile.dart';

class CatalogDirectoryResults extends ConsumerStatefulWidget {
  const CatalogDirectoryResults({
    super.key,
    required this.kind,
    required this.query,
    this.traitId,
    this.staffId,
    this.sliverHeader,
    this.bottomInset = 0,
    this.floatingActionButtonHeight = 0,
    this.onOpen,
  });

  final CatalogKind kind;
  final String query;
  final String? traitId;
  final String? staffId;
  final Widget? sliverHeader;
  final double bottomInset;
  final double floatingActionButtonHeight;
  final ValueChanged<CatalogEntry>? onOpen;

  @override
  ConsumerState<CatalogDirectoryResults> createState() =>
      CatalogDirectoryResultsState();
}

class CatalogDirectoryResultsState
    extends ConsumerState<CatalogDirectoryResults> {
  final _pageStarts = [1];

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
      sliverHeader: widget.sliverHeader,
      bottomInset: widget.bottomInset,
      floatingActionButtonHeight: widget.floatingActionButtonHeight,
      onPageChanged: (page) => setState(() {
        if (page < _pageStarts.length) {
          _pageStarts.removeLast();
        } else if (result.asData?.value.nextPage case final int next
            when page > _pageStarts.length) {
          _pageStarts.add(next);
        }
      }),
      onRetry: () => ref.invalidate(provider),
      itemBuilder: (context, entry) => CatalogResultTile(
        kind: widget.kind,
        entry: entry,
        onOpen: widget.onOpen == null ? null : () => widget.onOpen!(entry),
      ),
    );
  }
}
