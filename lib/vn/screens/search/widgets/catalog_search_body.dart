import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_confirmation_dialog.dart';
import '../../../../core/widgets/sliver_bottom_padding.dart';
import '../../../models/vndb_catalog.dart';
import '../../../providers/search_category_providers.dart';
import '../../catalog/widgets/catalog_directory_results.dart';
import '../../catalog/widgets/catalog_result_tile.dart';
import '../search_empty_placeholder.dart';
import '../search_loading_view.dart';
import 'search_sliver_app_bar.dart';
import 'search_status_scroll_view.dart';

final _debouncedCatalogQueryProvider = FutureProvider.autoDispose
    .family<String, String>((ref, query) {
      return Future.delayed(const Duration(milliseconds: 350), () => query);
    });

class CatalogSearchBody extends ConsumerWidget {
  const CatalogSearchBody({
    super.key,
    required this.kind,
    required this.query,
  });

  final CatalogKind kind;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentProvider = catalogSearchRecentsProvider(kind);

    if (query.isEmpty) {
      final recents = ref.watch(recentProvider);

      if (recents.isEmpty) {
        return SearchStatusScrollView(
          child: SearchEmptyPlaceholder(label: kind.label.toLowerCase()),
        );
      }

      return CustomScrollView(
        slivers: [
          const SearchSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                children: [
                  Text(
                    'Recent Searches',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () async {
                      final confirmed = await showAppConfirmationDialog(
                        context: context,
                        title: 'Clear Recent Searches?',
                        message: 'Clear recent ${kind.label.toLowerCase()}?',
                        confirmLabel: 'Clear',
                      );

                      if (context.mounted && confirmed) {
                        await ref.read(recentProvider.notifier).clear();
                      }
                    },
                    child: const Text('Clear All'),
                  ),
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: recents.length,
            itemBuilder: (context, index) {
              final entry = recents[index];

              return CatalogResultTile(
                entry: entry,
                kind: kind,
                onOpen: () => ref.read(recentProvider.notifier).add(entry),
              );
            },
          ),
          const SliverBottomPadding(height: 90),
        ],
      );
    }

    final term = ref.watch(_debouncedCatalogQueryProvider(query)).value;

    if (term == null) {
      return const SearchStatusScrollView(child: SearchLoadingView());
    }

    return CatalogDirectoryResults(
      key: ValueKey((kind, term)),
      kind: kind,
      query: term,
      sliverHeader: const SearchSliverAppBar(),
      bottomInset: 84,
      onOpen: (entry) => ref.read(recentProvider.notifier).add(entry),
    );
  }
}
