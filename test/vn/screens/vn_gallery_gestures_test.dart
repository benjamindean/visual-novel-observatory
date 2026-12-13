import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/vn_release.dart';
import 'package:visual_novel_observatory/vn/models/vn_screenshot.dart';
import 'package:visual_novel_observatory/vn/screens/vn_gallery/vn_gallery_screen.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('zoom locks paging and dismissal; page changes reset zoom', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const screenshots = [
      VnScreenshot(
        url: 'https://example.test/one.png',
        dims: [800, 600],
        release: VnRelease(
          id: 'r42',
          title: 'Winter edition',
          released: '2025-01-21',
        ),
      ),
      VnScreenshot(url: 'https://example.test/two.png', dims: [800, 600]),
    ];

    for (final screenshot in screenshots) {
      final provider = CachedNetworkImageProvider(screenshot.url);
      final image = await tester.runAsync(
        () => createTestImage(width: 80, height: 60, cache: false),
      );

      imageCache.putIfAbsent(
        provider,
        () => OneFrameImageStreamCompleter(
          SynchronousFuture(ImageInfo(image: image!)),
        ),
      );
      addTearDown(() => imageCache.evict(provider));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
        ],
        child: const MaterialApp(
          home: VnGalleryScreen(screenshots: screenshots, initialIndex: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final galleryFinder = find.byType(PhotoViewGallery);
    final gallery = tester.widget<PhotoViewGallery>(galleryFinder);
    final options = gallery.builder!(tester.element(galleryFinder), 0);
    final controller = options.controller!;
    final contained = controller.scale!;

    controller.scale = contained * 4;
    await tester.pumpAndSettle();

    expect(
      tester.widget<PhotoViewGallery>(galleryFinder).scrollPhysics,
      isA<NeverScrollableScrollPhysics>(),
    );

    final dismissal = find.ancestor(
      of: galleryFinder,
      matching: find.byType(AnimatedContainer),
    );
    final restingTransform = tester
        .widget<AnimatedContainer>(dismissal)
        .transform;

    await tester.drag(galleryFinder, const Offset(0, 180));
    await tester.pumpAndSettle();
    expect(controller.position.dy, greaterThan(0));
    await tester.drag(galleryFinder, const Offset(-240, 0));
    await tester.pumpAndSettle();

    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Winter edition'), findsOneWidget);
    expect(find.text('Release r42 · 21 Jan 2025'), findsOneWidget);
    expect(
      tester.widget<AnimatedContainer>(dismissal).transform,
      restingTransform,
    );

    controller.scale = contained;
    await tester.pumpAndSettle();
    expect(
      tester.widget<PhotoViewGallery>(galleryFinder).scrollPhysics,
      isA<BouncingScrollPhysics>(),
    );

    await tester.drag(galleryFinder, const Offset(-340, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Winter edition'), findsNothing);
    expect(controller.position, Offset.zero);
    expect(controller.scale ?? contained, contained);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
        ],
        child: MaterialApp(
          home: VnGalleryScreen(
            screenshots: [screenshots.first],
            initialIndex: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 / 1'), findsOneWidget);
    expect(tester.widget<PhotoViewGallery>(galleryFinder).itemCount, 1);
    expect(tester.takeException(), isNull);
  });
}
