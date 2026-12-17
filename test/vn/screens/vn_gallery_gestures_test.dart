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
import 'package:visual_novel_observatory/vn/screens/vn_gallery/widgets/vn_gallery_controls.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('the counter toggles the title and keeps the year visible', (
    tester,
  ) async {
    const size = Size(320, 640);
    const title = 'Northern Lights – Winter Edition with Developer Commentary';
    const screenshot = VnScreenshot(
      release: VnRelease(id: 'r42', title: title, released: '2025-01-21'),
    );

    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> showPage(int index) async {
      await tester.pumpWidget(
        testMaterialApp(
          MediaQuery(
            data: const MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(2),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: VnGalleryControls(
                index: index,
                count: 2,
                screenshot: index == 0
                    ? screenshot
                    : const VnScreenshot(
                        release: VnRelease(
                          id: 'r43',
                          title: 'Spring edition',
                          released: '2026',
                        ),
                      ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await showPage(0);

    final counter = find.text('1 / 2');
    final position = tester.getCenter(counter);

    expect(find.text(title), findsNothing);
    expect(find.text('2025'), findsNothing);
    final toggle = tester.widget<InkWell>(
      find.ancestor(of: counter, matching: find.byType(InkWell)),
    );

    expect(toggle.splashFactory, NoSplash.splashFactory);
    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text(title), findsOneWidget);
    expect(find.text('2025').hitTestable(), findsOneWidget);
    expect(find.textContaining('r42'), findsNothing);
    expect(find.textContaining('21 Jan'), findsNothing);
    expect(tester.getCenter(counter), position);

    await showPage(1);
    expect(find.text('Spring edition'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('2025'), findsNothing);
    expect(find.text(title), findsNothing);

    await tester.tap(find.text('2 / 2'));
    await tester.pumpAndSettle();
    expect(find.text('Spring edition'), findsNothing);
    await showPage(0);
    expect(find.text(title), findsNothing);
    expect(find.text('2025'), findsNothing);
  });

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

    final info = find.byIcon(Icons.info_outline_rounded);

    expect(info, findsOneWidget);
    expect(find.text('Winter edition'), findsNothing);
    await tester.tap(find.text('1 / 2'));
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
    expect(find.text('2025'), findsOneWidget);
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
    expect(info, findsNothing);
    expect(find.text('Winter edition'), findsNothing);
    expect(controller.position, Offset.zero);
    expect(controller.scale ?? contained, contained);
    expect(tester.takeException(), isNull);

    await tester.drag(galleryFinder, const Offset(340, 0));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Winter edition'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);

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
    expect(find.text('Winter edition'), findsNothing);
    expect(info, findsOneWidget);
    expect(tester.widget<PhotoViewGallery>(galleryFinder).itemCount, 1);
    expect(tester.takeException(), isNull);
  });
}
