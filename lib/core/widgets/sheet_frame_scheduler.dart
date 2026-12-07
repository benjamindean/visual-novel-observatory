import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps frames flowing while an iOS modal sheet is between its endpoints.
/// Sheet drags update the route animation without scroll notifications.
class SheetFrameScheduler extends StatefulWidget {
  const SheetFrameScheduler({super.key, required this.child});

  final Widget child;

  @override
  State<SheetFrameScheduler> createState() => _SheetFrameSchedulerState();
}

class _SheetFrameSchedulerState extends State<SheetFrameScheduler>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  Animation<double>? _animation;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {});
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;

    if (_animation != animation) {
      _animation?.removeStatusListener(_onStatus);
      _animation = animation;
      _animation?.addStatusListener(_onStatus);
    }

    _updateTicker();
  }

  void _onStatus(AnimationStatus status) => _updateTicker();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _updateTicker();

  void _updateTicker() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final isForeground =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;

    if (isForeground && (_animation?.status.isAnimating ?? false)) {
      // Public route status changes also cover manual drags. No gesture
      // recognizer, widget rebuild, or repaint is added. See
      // docs/performance-review.md for evidence and removal criteria.
      if (!_ticker.isActive) {
        _ticker.start();
      }
    } else {
      _ticker.stop();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;

  @override
  void dispose() {
    _animation?.removeStatusListener(_onStatus);
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }
}
