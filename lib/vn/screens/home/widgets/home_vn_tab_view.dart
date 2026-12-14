import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/navigation/app_navigation_scope.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../core/widgets/scrolling_tab_view.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/sliver_bottom_padding.dart';
import '../../../widgets/vn_list_load_more.dart';
import '../../../../theme/app_theme.dart';
import '../../../providers/vn_providers.dart';
import '../../../widgets/detail_section_title.dart';
import '../../../widgets/vn_card.dart';
import 'home_sliver_app_bar.dart';

class HomeVnTabView extends ConsumerWidget {
  const HomeVnTabView({super.key, required this.tab});

  final HomeTabDefinition tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = homeVnListProvider(tab.id);
    final listState = ref.watch(provider);
    final useRecents =
        listState.vns.isEmpty &&
        tab.id == HomeTabIds.mostPopular &&
        (listState.isLoading || listState.errorMessage != null);
    final vns = useRecents
        ? ref.watch(recentlyOpenedSearchProvider)
        : listState.vns;

    return AppRefreshIndicator(
      onRefresh: () => ref.read(provider.notifier).refresh(),
      builder: (physics, refreshSliver) =>
          NotificationListener<ScrollUpdateNotification>(
            onNotification: (notification) {
              if (notification.depth == 0 &&
                  notification.metrics.axis == Axis.vertical &&
                  (notification.scrollDelta ?? 0) > 0 &&
                  !useRecents &&
                  vns.isNotEmpty &&
                  notification.metrics.extentAfter < 200) {
                ref.read(provider.notifier).fetchVns();
              }

              return false;
            },
            child: CustomScrollView(
              key: PageStorageKey('home_tab_scroll_${tab.id}'),
              physics: physics,
              slivers: [
                HomeSliverAppBar(tab: tab),
                refreshSliver,
                if (vns.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: listState.isLoading
                          ? CircularProgressIndicator(
                              color: context.appAccentTeal,
                            )
                          : AppEmptyState(
                              icon: Icons.menu_book_outlined,
                              message: listState.errorMessage == null
                                  ? 'No visual novels found.'
                                  : 'No saved titles for this tab.',
                            ),
                    ),
                  )
                else ...[
                  if (useRecents)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: DetailSectionTitle('Recently viewed'),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                            showReleaseDate:
                                tab.id == HomeTabIds.upcomingReleases,
                            onTap: () => context.push('/detail', extra: vn),
                          );
                        },
                        childCount: vns.length,
                      ),
                    ),
                  ),
                  VnListLoadMore(
                    isLoading: listState.isLoadMore,
                    errorMessage: listState.errorMessage,
                    onRetry: () => ref.read(provider.notifier).retry(),
                  ),
                  SliverBottomPadding(
                    height:
                        ScrollingTabView.bottomBarHeight +
                        AppNavigationScope.heightOf(context),
                  ),
                ],
              ],
            ),
          ),
    );
  }
}
