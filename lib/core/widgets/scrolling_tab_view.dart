import 'package:material_ui/material_ui.dart';

import '../navigation/app_navigation_scope.dart';

class ScrollingTabView extends StatefulWidget {
  const ScrollingTabView({
    super.key,
    required this.children,
    required this.bottomBar,
    this.physics,
  });

  static const bottomBarHeight = 48.0;

  final List<Widget> children;
  final Widget bottomBar;
  final ScrollPhysics? physics;

  @override
  State<ScrollingTabView> createState() => ScrollingTabViewState();
}

class ScrollingTabViewState extends State<ScrollingTabView> {
  static const _directionThreshold = 12.0;

  final _showBottomBar = ValueNotifier(true);
  TabController? _controller;
  int? _selectedIndex;
  double _scrollDistance = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = DefaultTabController.of(context);

    if (controller != _controller) {
      _controller?.removeListener(_onTabChanged);
      _controller = controller;
      _selectedIndex = controller.index;
      _showBar();
      controller.addListener(_onTabChanged);
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTabChanged);
    _showBottomBar.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    final index = _controller?.index;

    if (_selectedIndex != index) {
      _selectedIndex = index;
      _showBar();
    }
  }

  void _showBar() {
    _scrollDistance = 0;
    _showBottomBar.value = true;
  }

  bool _onScrollMetrics(ScrollMetricsNotification notification) {
    final metrics = notification.metrics;

    if (notification.depth == 1 &&
        metrics.axis == Axis.vertical &&
        metrics.maxScrollExtent <= metrics.minScrollExtent) {
      _showBar();
    }

    return false;
  }

  bool _onScrollUpdate(ScrollUpdateNotification notification) {
    final metrics = notification.metrics;

    // The label's scroll view is inside one horizontal TabBarView viewport.
    if (notification.depth != 1 || metrics.axis != Axis.vertical) {
      return false;
    }

    final current = metrics.pixels.clamp(
      metrics.minScrollExtent,
      metrics.maxScrollExtent,
    );

    if (current <= metrics.minScrollExtent) {
      _showBar();
      return false;
    }

    // Ignore distance outside the bounds so bounce-back cannot flip the bar.
    final previous = (metrics.pixels - (notification.scrollDelta ?? 0)).clamp(
      metrics.minScrollExtent,
      metrics.maxScrollExtent,
    );
    final distance = (current - previous).toDouble();

    if (distance == 0) {
      return false;
    }

    if ((distance > 0) != _showBottomBar.value) {
      _scrollDistance = 0;
      return false;
    }

    _scrollDistance += distance;

    if (_scrollDistance.abs() >= _directionThreshold) {
      _scrollDistance = 0;
      _showBottomBar.value = distance < 0;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final navigationBar = AppNavigationScope.barOf(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: _onScrollMetrics,
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: _onScrollUpdate,
            child: TabBarView(
              physics: widget.physics,
              children: widget.children,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ClipRect(
            child: ValueListenableBuilder<bool>(
              valueListenable: _showBottomBar,
              child: RepaintBoundary(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: ScrollingTabView.bottomBarHeight,
                      child: widget.bottomBar,
                    ),
                    if (navigationBar != null)
                      MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: navigationBar,
                      ),
                  ],
                ),
              ),
              builder: (context, visible, child) => AnimatedSlide(
                offset: visible ? Offset.zero : const Offset(0, 1),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: ExcludeSemantics(
                  excluding: !visible,
                  child: ExcludeFocus(
                    excluding: !visible,
                    child: IgnorePointer(ignoring: !visible, child: child),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
