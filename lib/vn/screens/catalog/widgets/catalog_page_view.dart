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
  });

  final AsyncValue<CatalogPage<T>> result;
  final int page;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onRetry;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return result.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      data: (data) => Column(
        children: [
          Expanded(
            child: data.entries.isEmpty
                ? Center(child: Text(emptyMessage))
                : ListView.builder(
                    key: ValueKey(page),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: data.entries.length,
                    itemBuilder: (context, index) =>
                        itemBuilder(context, data.entries[index]),
                  ),
          ),
          if (page > 1 || data.hasMore)
            SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 8),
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
                    onPressed: data.hasMore
                        ? () => onPageChanged(page + 1)
                        : null,
                  ),
                ],
              ),
            )
          else
            const SafeArea(top: false, child: SizedBox.shrink()),
        ],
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
          Text(cleanErrorMessage(error), textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
