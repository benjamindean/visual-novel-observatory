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
  });

  final int page;
  final bool hasNextPage;
  final ValueChanged<int> onPageChanged;
  final Widget Function(BuildContext, double bottomPadding) builder;

  /// Height of a separate floating action button beside the pager, if present.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final showPagination = page > 1 || hasNextPage;
    final bottom = contentBottomPadding(
      context,
      spacing: bottomInset > 0
          ? kFloatingActionButtonMargin +
                (bottomInset - AppPagination.height) / 2
          : 12,
    );
    final controlsHeight = math.max(
      bottomInset,
      showPagination ? AppPagination.height : 0.0,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        builder(context, bottom + 12 + controlsHeight),
        if (showPagination)
          Positioned(
            left: 0,
            right: 0,
            bottom: bottom,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AppPagination(
                page: page,
                onPrevious: page > 1 ? () => onPageChanged(page - 1) : null,
                onNext: hasNextPage ? () => onPageChanged(page + 1) : null,
              ),
            ),
          ),
      ],
    );
  }
}
