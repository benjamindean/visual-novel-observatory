import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/vn_providers.dart';
import '../../../../core/utils/error_utils.dart';

import '../search_empty_placeholder.dart';
import '../search_error_view.dart';
import '../search_loading_view.dart';
import '../search_no_results.dart';
import '../search_recent_list.dart';
import '../search_results_grid.dart';
import 'search_status_scroll_view.dart';
import '../../../providers/search_category_providers.dart';
import 'catalog_search_body.dart';

class SearchBody extends ConsumerWidget {
  const SearchBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = ref.watch(searchCategoryProvider).kind;

    if (kind != null) {
      final query = ref.watch(searchScreenQueryProvider);

      return CatalogSearchBody(kind: kind, query: query.trim());
    }

    final request = ref.watch(vnSearchRequestProvider);

    if (request == null) {
      final recentVns = ref.watch(recentlyOpenedSearchProvider);

      if (recentVns.isEmpty) {
        return const SearchStatusScrollView(
          child: SearchEmptyPlaceholder(),
        );
      }

      return SearchRecentList(recentVns: recentVns);
    }

    final searchState = ref.watch(vnSearchProvider);

    if (searchState.isLoading && searchState.vns.isEmpty) {
      return const SearchStatusScrollView(
        child: SearchLoadingView(),
      );
    }

    if (searchState.errorMessage == vndbConnectionMessage &&
        searchState.vns.isEmpty &&
        ref.watch(searchFiltersProvider) == defaultSearchFilters) {
      final term = request.term.toLowerCase();
      final matches = ref.watch(recentlyOpenedSearchProvider).where((vn) {
        return vn.title.toLowerCase().contains(term) ||
            (vn.altTitle?.toLowerCase().contains(term) ?? false) ||
            vn.titles.any(
              (title) =>
                  title.title.toLowerCase().contains(term) ||
                  (title.latin?.toLowerCase().contains(term) ?? false),
            );
      }).toList();

      return matches.isEmpty
          ? const SearchStatusScrollView(
              child: SearchErrorView(
                errorMessage: 'No saved results for this search.',
              ),
            )
          : SearchResultsGrid(
              searchState: searchState.copyWith(vns: matches, hasMore: false),
            );
    }

    if (searchState.errorMessage != null && searchState.vns.isEmpty) {
      return SearchStatusScrollView(
        child: SearchErrorView(errorMessage: searchState.errorMessage!),
      );
    }

    if (searchState.vns.isEmpty) {
      return const SearchStatusScrollView(
        child: SearchNoResults(),
      );
    }

    return SearchResultsGrid(
      searchState: searchState,
    );
  }
}
