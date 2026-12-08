import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'scroll_frame_scheduler.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final decoratedChild = super.buildOverscrollIndicator(
      context,
      child,
      details,
    );

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return decoratedChild;
    }

    // ScrollBehavior provides a wrapper per scrollable, including nested lists
    // and modal sheets. Keep the workaround here rather than on individual
    // screens. Flutter's normal physics and overscroll decoration stay intact.
    return ScrollFrameScheduler(child: decoratedChild);
  }
}
