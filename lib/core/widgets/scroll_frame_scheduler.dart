import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

class ScrollFrameScheduler extends StatefulWidget {
  const ScrollFrameScheduler({super.key, required this.child});

  final Widget child;

  @override
  State<ScrollFrameScheduler> createState() => _ScrollFrameSchedulerState();
}

class _ScrollFrameSchedulerState extends State<ScrollFrameScheduler>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _scrollTicker;

  @override
  void initState() {
    super.initState();
    _scrollTicker = createTicker((_) {});
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _scrollTicker.stop();
    }
  }

  bool _onScroll(ScrollNotification notification) {
    final lifecycle = WidgetsBinding.instance.lifecycleState;

    if (notification.depth != 0 ||
        (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
      return false;
    }

    if (notification is ScrollEndNotification) {
      _scrollTicker.stop();
    } else if ((notification is ScrollStartNotification &&
            notification.dragDetails != null) ||
        (notification is ScrollUpdateNotification &&
            notification.dragDetails != null)) {
      // Keeps iOS short drag reversals smooth while this scrollable is active.
      // No widget rebuild or repaint is requested by the ticker. See
      // docs/performance-review.md for device evidence and removal criteria.
      if (!_scrollTicker.isActive) {
        _scrollTicker.start();
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.child,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollTicker.dispose();
    super.dispose();
  }
}
