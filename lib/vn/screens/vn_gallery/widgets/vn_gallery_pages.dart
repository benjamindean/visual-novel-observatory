import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../../../../settings/providers/settings_provider.dart';
import '../../../models/vn_screenshot.dart';
import '../../../utils/vndb_content_sensitivity.dart';
import 'vn_gallery_image_page.dart';

class VnGalleryPages extends ConsumerStatefulWidget {
  const VnGalleryPages({
    super.key,
    required this.screenshots,
    required this.initialIndex,
    required this.onPageChanged,
    required this.onZoomChanged,
  });

  final List<VnScreenshot> screenshots;
  final int initialIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<bool> onZoomChanged;

  @override
  ConsumerState<VnGalleryPages> createState() => VnGalleryPagesState();
}

class VnGalleryPagesState extends ConsumerState<VnGalleryPages> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _currentIndex = widget.initialIndex;
  final _revealedIndices = <int>{};
  final _controllers = <int, PhotoViewController>{};
  final _scaleStates = <int, PhotoViewScaleStateController>{};
  final _subscriptions = <StreamSubscription<PhotoViewControllerValue>>[];
  final _containedScales = <int, double>{};
  bool _isZoomed = false;

  PhotoViewController _controllerFor(int index) {
    return _controllers.putIfAbsent(index, () {
      final controller = PhotoViewController();

      _subscriptions.add(
        controller.outputStateStream.listen((value) {
          if (!mounted || index != _currentIndex) {
            return;
          }

          final containedScale = _containedScales[index] ?? 1;

          _setZoomed((value.scale ?? containedScale) > containedScale * 1.001);
        }),
      );

      return controller;
    });
  }

  void _setZoomed(bool zoomed) {
    if (_isZoomed == zoomed) {
      return;
    }

    setState(() => _isZoomed = zoomed);
    widget.onZoomChanged(zoomed);
  }

  void _onPageChanged(int index) {
    final previous = _currentIndex;

    _currentIndex = index;
    _controllers[previous]?.reset();
    _scaleStates[previous]?.reset();
    _setZoomed(false);
    widget.onPageChanged(index);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final controller in _scaleStates.values) {
      controller.dispose();
    }
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(
      settingsProvider.select(
        (settings) => (
          disableExplicitContent: settings.disableExplicitContent,
          blurSexualContent: settings.blurSexualContent,
          blurViolentContent: settings.blurViolentContent,
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final pageSize = constraints.biggest;

        return PhotoViewGallery.builder(
          pageController: _pages,
          itemCount: widget.screenshots.length,
          scrollPhysics: _isZoomed
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          backgroundDecoration: const BoxDecoration(color: Colors.transparent),
          allowImplicitScrolling: true,
          onPageChanged: _onPageChanged,
          builder: (context, index) {
            final screenshot = widget.screenshots[index];
            final reasons = vndbContentSensitivityReasons(
              sexual: screenshot.sexual,
              violence: screenshot.violence,
              blurSexualContent: settings.blurSexualContent,
              blurViolentContent: settings.blurViolentContent,
            );
            final shouldBlur =
                reasons.isNotEmpty &&
                (settings.disableExplicitContent ||
                    !_revealedIndices.contains(index));
            final dims = screenshot.dims;
            final imageSize = dims.length >= 2 && dims[0] > 0 && dims[1] > 0
                ? Size(dims[0].toDouble(), dims[1].toDouble())
                : pageSize;
            final childSize = shouldBlur ? pageSize : imageSize;

            _containedScales[index] = math.min(
              pageSize.width / childSize.width,
              pageSize.height / childSize.height,
            );

            return PhotoViewGalleryPageOptions.customChild(
              controller: _controllerFor(index),
              scaleStateController: _scaleStates.putIfAbsent(
                index,
                PhotoViewScaleStateController.new,
              ),
              childSize: childSize,
              minScale: PhotoViewComputedScale.contained,
              initialScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 4,
              disableGestures: shouldBlur,
              child: VnGalleryImagePage(
                imageUrl: screenshot.url,
                imageSize: imageSize,
                shouldBlur: shouldBlur,
                reasons: reasons,
                onReveal: () => setState(() => _revealedIndices.add(index)),
              ),
            );
          },
        );
      },
    );
  }
}
