import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_navigation_scope.dart';
import '../../../../core/utils/error_utils.dart';
import '../../../../core/widgets/scrolling_tab_view.dart';
import '../../../../core/widgets/sliver_bottom_padding.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vndb_label.dart';
import '../../../providers/vn_providers.dart';
import '../../../widgets/vn_card.dart';
import 'library_empty_label_view.dart';
import 'library_sliver_app_bar.dart';

class LibraryTabView extends ConsumerWidget {
  const LibraryTabView({
    super.key,
    required this.label,
  });

  final VndbLabel label;

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(userUlistProvider.notifier).fetchAllEntries();
    } catch (error) {
      final message = cleanErrorMessage(error);

      if (context.mounted && message != vndbConnectionMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(
      userUlistProvider.select((list) => list.isLoading && !list.hasValue),
    );
    final vns = ref.watch(libraryVnsByLabelProvider(label.id));

    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: context.appAccentTeal,
        ),
      );
    }

    return RefreshIndicator(
      key: ValueKey('refresh_${label.id}'),
      onRefresh: () => _refresh(context, ref),
      color: context.appAccentTeal,
      backgroundColor: context.appSurface,
      child: vns.isEmpty
          ? LibraryEmptyLabelView(label: label)
          : CustomScrollView(
              key: PageStorageKey('library_grid_${label.id}'),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                LibrarySliverAppBar(title: label.label ?? 'Library'),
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
