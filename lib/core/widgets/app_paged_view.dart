import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_pagination.dart';
import 'content_bottom_padding.dart';

class AppPagedView extends StatelessWidget {
  const AppPagedView({
    super.key,
    required this.page,
    required this.hasNextPage,
    required this.onPageChanged,
    required this.builder,
    this.bottomInset = 0,
    this.floatingActionButtonHeight = 0,
  });

  final int page;
  final bool hasNextPage;
  final ValueChanged<int> onPageChanged;
  final Widget Function(BuildContext, double bottomPadding) builder;

  /// Space reserved below the pager, such as a floating search input.
  final double bottomInset;

  /// Height of a separate floating action button beside the pager, if present.
  final double floatingActionButtonHeight;

  @override
  Widget build(BuildContext context) {
    final showPagination = page > 1 || hasNextPage;
    final bottom = contentBottomPadding(
      context,
      spacing:
          bottomInset +
          (floatingActionButtonHeight > 0
              ? kFloatingActionButtonMargin +
                    (floatingActionButtonHeight - AppPagination.height) / 2
              : 12),
    );
    final controlsHeight = math.max(
      floatingActionButtonHeight,
      showPagination ? AppPagination.height : 0.0,
    );
    final gap = controlsHeight > 0 ? floatingControlGap : 12.0;

    return Stack(
      fit: StackFit.expand,
      children: [
        builder(context, bottom + controlsHeight + gap),
        if (showPagination)
          Positioned.fill(
            bottom: bottom,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Leave at least one result visible above the search input.
                if (bottomInset > 0 &&
                    constraints.maxHeight < AppPagination.height + 96 &&
                    View.of(context).viewInsets.bottom > 0) {
                  return const SizedBox.shrink();
                }

                return Align(
                  alignment: Alignment.bottomCenter,
                  child: AppPagination(
                    page: page,
                    onPrevious: page > 1 ? () => onPageChanged(page - 1) : null,
                    onNext: hasNextPage ? () => onPageChanged(page + 1) : null,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
