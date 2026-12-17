import 'dart:async';

import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/services.dart';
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return CustomRefreshIndicator(
      onRefresh: () {
        unawaited(HapticFeedback.mediumImpact());
        return onRefresh();
      },
      durations: RefreshIndicatorDurations(
        settleDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 140),
        cancelDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 180),
        finalizeDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 160),
      ),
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
            _RefreshSliver(animation: controller, reduceMotion: reduceMotion),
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
  const _RefreshSliver({required this.animation, required this.reduceMotion});

  static const _height = 96.0;

  final IndicatorController animation;
  final bool reduceMotion;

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

          final reveal = animation.state.isFinalizing && !reduceMotion
              ? Curves.easeInOutCubic.transform(progress)
              : progress;
          // Keep some resistance beyond the trigger and spring back on release.
          final stretch = reduceMotion
              ? 0.0
              : (animation.value - progress) * 32;

          return ClipRect(
            child: ColoredBox(
              color: context.appBackground,
              child: SizedBox(
                height: _height * reveal + stretch,
                width: double.infinity,
                child: OverflowBox(
                  minHeight: _height,
                  maxHeight: _height,
                  child: Center(
                    child: Opacity(
                      opacity: Curves.easeOut.transform(reveal),
                      child: Transform.scale(
                        scale: reduceMotion
                            ? 1
                            : Curves.easeOutBack.transform(reveal),
                        child: ring,
                      ),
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
