import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/error_utils.dart';
import '../../../../core/widgets/app_paged_view.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/sliver_bottom_padding.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vndb_catalog.dart';

class CatalogPageView<T> extends StatelessWidget {
  const CatalogPageView({
    super.key,
    required this.result,
    required this.page,
    required this.onPageChanged,
    required this.onRetry,
    required this.itemBuilder,
    this.emptyMessage = 'No results on this page.',
    this.sliverHeader,
    this.bottomInset = 0,
    this.floatingActionButtonHeight = 0,
  });

  final AsyncValue<CatalogPage<T>> result;
  final int page;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onRetry;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyMessage;
  final Widget? sliverHeader;
  final double bottomInset;
  final double floatingActionButtonHeight;

  @override
  Widget build(BuildContext context) {
    final header = sliverHeader;
    final data = result.asData?.value;
    final hasMore = data?.hasMore ?? false;

    return AppPagedView(
      page: page,
      hasNextPage: hasMore,
      onPageChanged: onPageChanged,
      bottomInset: bottomInset,
      floatingActionButtonHeight: floatingActionButtonHeight,
      builder: (context, bottomPadding) => CustomScrollView(
        key: ValueKey(page),
        primary: false,
        physics: const BouncingScrollPhysics(),
        slivers: [
          ?header,
          if (data != null && data.entries.isNotEmpty) ...[
            SliverList.builder(
              itemCount: data.entries.length,
              itemBuilder: (context, index) =>
                  itemBuilder(context, data.entries[index]),
            ),
            SliverBottomPadding(height: bottomPadding),
          ] else
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomPadding),
                child: result.when(
                  skipLoadingOnRefresh: false,
                  skipLoadingOnReload: false,
                  data: (_) => AppEmptyState(
                    icon: Icons.search_off_rounded,
                    message: emptyMessage,
                  ),
                  loading: () => Center(
                    child: CircularProgressIndicator(
                      color: context.appAccentTeal,
                      semanticsLabel: 'Loading results',
                    ),
                  ),
                  error: (error, _) => CatalogLoadError(
                    error: error,
                    onRetry: onRetry,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CatalogLoadError extends StatelessWidget {
  const CatalogLoadError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = cleanErrorMessage(error);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message == vndbConnectionMessage ? 'No saved results.' : message,
              textAlign: TextAlign.center,
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
