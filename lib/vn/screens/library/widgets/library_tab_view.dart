import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_navigation_scope.dart';
import '../../../../core/widgets/scrolling_tab_view.dart';
import '../../../../core/widgets/sliver_bottom_padding.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vndb_label.dart';
import '../../../providers/vn_providers.dart';
import '../../../widgets/vn_card.dart';
import 'library_empty_label_view.dart';
import 'library_refresh_indicator.dart';
import 'library_sliver_app_bar.dart';
import 'library_status_scroll_view.dart';

class LibraryTabView extends ConsumerWidget {
  const LibraryTabView({
    super.key,
    required this.label,
  });

  final VndbLabel label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (isLoading, failed) = ref.watch(
      userUlistProvider.select(
        (list) => (
          list.isLoading && !list.hasValue,
          list.hasError || list.value?.syncErrorMessage != null,
        ),
      ),
    );
    final vns = ref.watch(libraryVnsByLabelProvider(label.id));

    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: context.appAccentTeal,
        ),
      );
    }

    if (failed && vns.isEmpty) {
      return LibraryRefreshIndicator(
        builder: (physics, refreshSliver) => LibraryStatusScrollView(
          physics: physics,
          refreshSliver: refreshSliver,
          icon: Icons.sync_problem_rounded,
          message: 'Could not sync your library. Pull down to retry.',
        ),
      );
    }

    return LibraryRefreshIndicator(
      key: ValueKey('refresh_${label.id}'),
      builder: (physics, refreshSliver) => vns.isEmpty
          ? LibraryEmptyLabelView(
              label: label,
              physics: physics,
              refreshSliver: refreshSliver,
            )
          : CustomScrollView(
              key: PageStorageKey('library_grid_${label.id}'),
              physics: physics,
              slivers: [
                LibrarySliverAppBar(title: label.label ?? 'Library'),
                refreshSliver,
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    16,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 2 / 3,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final vn = vns[index];

                        return VnCard(
                          vn: vn,
                          onTap: () {
                            context.push('/detail', extra: vn);
                          },
                        );
                      },
                      childCount: vns.length,
                    ),
                  ),
                ),
                SliverBottomPadding(
                  height:
                      ScrollingTabView.bottomBarHeight +
                      AppNavigationScope.heightOf(context),
                ),
              ],
            ),
    );
  }
}
