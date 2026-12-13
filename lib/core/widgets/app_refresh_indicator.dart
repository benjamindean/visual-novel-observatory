import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.builder,
  });

  final RefreshCallback onRefresh;
  final Widget Function(ScrollPhysics physics, Widget refreshSliver) builder;

  @override
  Widget build(BuildContext context) {
    return CustomRefreshIndicator(
      onRefresh: onRefresh,
      offsetToArmed: 72,
      autoRebuild: false,
      trailingScrollIndicatorVisible: false,
      builder: (context, child, controller) =>
          _RefreshControllerScope(controller: controller, child: child),
      child: Builder(
        builder: (context) {
          final controller = context
              .dependOnInheritedWidgetOfExactType<_RefreshControllerScope>()!
              .controller;

          return builder(
            ClampingWithOverscrollPhysics(
              state: controller,
              parent: const AlwaysScrollableScrollPhysics(),
            ),
            _RefreshSliver(animation: controller),
          );
        },
      ),
    );
  }
}

class _RefreshControllerScope extends InheritedWidget {
  const _RefreshControllerScope({
    required this.controller,
    required super.child,
  });

  final IndicatorController controller;

  @override
  bool updateShouldNotify(_RefreshControllerScope oldWidget) =>
      oldWidget.controller != controller;
}

class _RefreshSliver extends StatelessWidget {
  const _RefreshSliver({required this.animation});

  static const _height = 56.0;

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: AnimatedBuilder(
        animation: animation,
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: context.appAccentTeal,
            semanticsLabel: 'Refresh',
          ),
        ),
        builder: (context, ring) {
          final progress = animation.value.clamp(0.0, 1.0);

          if (progress == 0) {
            return const SizedBox.shrink();
          }

          return ClipRect(
            child: ColoredBox(
              color: context.colorScheme.surfaceContainer,
              child: SizedBox(
                height: _height * progress,
                width: double.infinity,
                child: OverflowBox(
                  minHeight: _height,
                  maxHeight: _height,
                  child: Center(
                    child: Opacity(
                      opacity: Curves.easeIn.transform(progress),
                      child: ring,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
