import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'widgets/vn_gallery_controls.dart';
import 'widgets/vn_gallery_pages.dart';
import '../../models/vn_screenshot.dart';
import '../../../theme/app_theme.dart';

class VnGalleryScreen extends StatefulWidget {
  final List<VnScreenshot> screenshots;
  final int initialIndex;

  const VnGalleryScreen({
    super.key,
    required this.screenshots,
    required this.initialIndex,
  });

  @override
  State<VnGalleryScreen> createState() => _VnGalleryScreenState();
}

class _VnGalleryScreenState extends State<VnGalleryScreen> {
  static const double _dismissDistanceThreshold = 120.0;
  static const double _dismissVelocityThreshold = 700.0;
  static const Duration _snapBackDuration = Duration(milliseconds: 350);
  static const Duration _dismissDuration = Duration(milliseconds: 350);

  late final ThemeData _galleryTheme = AppTheme.darkTheme;
  late Widget _pages;
  late int _currentIndex;
  bool _isZoomed = false;

  double _dragOffset = 0.0;
  bool _isDragging = false;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();

    _resetGallery();
  }

  @override
  void didUpdateWidget(covariant VnGalleryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialIndex != widget.initialIndex ||
        !listEquals(oldWidget.screenshots, widget.screenshots)) {
      _resetGallery();
    }
  }

  void _resetGallery() {
    _currentIndex = widget.initialIndex;
    _isZoomed = false;
    _dragOffset = 0;
    _isDragging = false;
    _isDismissing = false;
    _pages = RepaintBoundary(
      key: UniqueKey(),
      child: VnGalleryPages(
        screenshots: widget.screenshots,
        initialIndex: widget.initialIndex,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        onZoomChanged: (zoomed) => setState(() => _isZoomed = zoomed),
      ),
    );
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (_isDismissing || _isZoomed) {
      return;
    }

    setState(() {
      _dragOffset += details.primaryDelta ?? 0.0;
      _isDragging = true;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_isDismissing || _isZoomed) {
      return;
    }

    final velocity = details.primaryVelocity ?? 0.0;
    final hasDismissDistance = _dragOffset.abs() > _dismissDistanceThreshold;
    final hasDismissVelocity = velocity.abs() > _dismissVelocityThreshold;

    if (hasDismissDistance || hasDismissVelocity) {
      final direction = hasDismissVelocity ? velocity.sign : _dragOffset.sign;
      final screenHeight = MediaQuery.sizeOf(context).height;

      setState(() {
        _dragOffset = direction * (screenHeight + 120.0);
        _isDragging = false;
        _isDismissing = true;
      });
    } else {
      setState(() {
        _dragOffset = 0.0;
        _isDragging = false;
      });
    }
  }

  void _onVerticalDragCancel() {
    setState(() {
      _dragOffset = 0;
      _isDragging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dragRatio = (_dragOffset.abs() / 300.0).clamp(0.0, 1.0);
    final bgOpacity = (1.0 - dragRatio).clamp(0.0, 1.0);
    final controlsOpacity = (1.0 - dragRatio * 1.8).clamp(0.0, 1.0);
    final chromeAnimationDuration = _isDragging
        ? Duration.zero
        : _isDismissing
        ? _dismissDuration
        : _snapBackDuration;

    return Theme(
      data: _galleryTheme,
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: Color.fromRGBO(0, 0, 0, bgOpacity),
            body: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onVerticalDragUpdate: _isZoomed
                        ? null
                        : _onVerticalDragUpdate,
                    onVerticalDragEnd: _isZoomed ? null : _onVerticalDragEnd,
                    onVerticalDragCancel: _isZoomed
                        ? null
                        : _onVerticalDragCancel,
                    child: AnimatedContainer(
                      duration: _isDragging
                          ? Duration.zero
                          : _isDismissing
                          ? _dismissDuration
                          : _snapBackDuration,
                      curve: _isDismissing
                          ? Curves.decelerate
                          : Curves.easeOutCubic,
                      onEnd: () {
                        if (!_isDismissing || !mounted) {
                          return;
                        }

                        context.pop();
                      },
                      transformAlignment: Alignment.center,
                      transform: Matrix4.translationValues(
                        0.0,
                        _dragOffset,
                        0.0,
                      ),
                      child: _pages,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    ignoring: _isDismissing,
                    child: AnimatedOpacity(
                      opacity: controlsOpacity,
                      duration: chromeAnimationDuration,
                      curve: _isDismissing
                          ? Curves.easeOutCubic
                          : Curves.easeOut,
                      child: VnGalleryControls(
                        key: _pages.key,
                        index: _currentIndex,
                        count: widget.screenshots.length,
                        screenshot: widget.screenshots[_currentIndex],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
