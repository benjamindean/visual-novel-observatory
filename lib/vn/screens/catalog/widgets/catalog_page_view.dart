import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/error_utils.dart';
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
  });

  final AsyncValue<CatalogPage<T>> result;
  final int page;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onRetry;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyMessage;
  final Widget? sliverHeader;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final header = sliverHeader;
    final data = result.asData?.value;
    final hasMore = data?.hasMore ?? false;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              key: ValueKey(page),
              physics: const BouncingScrollPhysics(),
              slivers: [
                ?header,
                if (data != null && data.entries.isNotEmpty)
                  SliverList.builder(
                    itemCount: data.entries.length,
                    itemBuilder: (context, index) =>
                        itemBuilder(context, data.entries[index]),
                  )
                else
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: result.when(
                      skipLoadingOnRefresh: false,
                      skipLoadingOnReload: false,
                      data: (_) => Center(child: Text(emptyMessage)),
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
              ],
            ),
          ),
          if (data != null && (page > 1 || hasMore))
            SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous page',
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: page > 1 ? () => onPageChanged(page - 1) : null,
                  ),
                  Text('Page $page'),
                  IconButton(
                    tooltip: 'Next page',
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: hasMore ? () => onPageChanged(page + 1) : null,
                  ),
                ],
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
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            cleanErrorMessage(error) == vndbConnectionMessage
                ? 'No saved results.'
                : cleanErrorMessage(error),
            textAlign: TextAlign.center,
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
