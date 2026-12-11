import 'package:flutter/rendering.dart'
    show OverScrollHeaderStretchConfiguration;
import 'package:material_ui/material_ui.dart';

import '../../../models/visual_novel.dart';
import '../../../widgets/detail_header.dart';
import 'vn_cover_release_reminders.dart';

class VnDetailCoverSliver extends StatelessWidget {
  const VnDetailCoverSliver({super.key, required this.vn});

  final VisualNovel vn;

  @override
  Widget build(BuildContext context) {
    final height =
        MediaQuery.sizeOf(context).height * 0.6 +
        MediaQuery.paddingOf(context).top;

    return SliverPersistentHeader(
      delegate: _CoverHeaderDelegate(
        height: height,
        child: SizedBox.expand(
          child: RepaintBoundary(
            child: DetailHeader(
              vn: vn,
              trailing: VnCoverReleaseReminders(vnId: vn.id),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoverHeaderDelegate extends SliverPersistentHeaderDelegate {
  _CoverHeaderDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  final stretchConfiguration = OverScrollHeaderStretchConfiguration();

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // Stretch through layout and reuse the cover widget on scroll.
    return child;
  }

  @override
  bool shouldRebuild(covariant _CoverHeaderDelegate oldDelegate) {
    return height != oldDelegate.height || child != oldDelegate.child;
  }
}
