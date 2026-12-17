import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/theme/app_theme.dart';
import 'package:visual_novel_observatory/vn/models/vn_screenshot.dart';
import 'package:visual_novel_observatory/vn/screens/vn_gallery/widgets/vn_gallery_controls.dart';
import 'package:visual_novel_observatory/vn/screens/vn_gallery/widgets/vn_gallery_counter.dart';

void main() {
  testWidgets('secondary text stays readable on app and gallery surfaces', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    const child = VnGalleryControls(
      index: 0,
      count: 1,
      screenshot: VnScreenshot(),
    );

    for (final name in AppTheme.themes.keys) {
      for (final (dark, black) in [
        (false, false),
        (true, false),
        (true, true),
      ]) {
        final theme = AppTheme.getTheme(
          name,
          isDark: dark,
          darkIsTrueBlack: black,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            themeAnimationDuration: Duration.zero,
            home: child,
          ),
        );
        final counter = find.byType(VnGalleryCounter);
        final context = tester.element(counter);
        final surfaces = [
          context.appBackground,
          context.appSurface,
          context.colorScheme.surfaceContainerHigh,
          context.colorScheme.surfaceContainerHighest,
          // The gallery always uses VNDB dark, even over bright screenshots.
          if (dark && name == 'vndb')
            Color.alphaBlend(
              tester.widget<VnGalleryCounter>(counter).background,
              Colors.white,
            ),
        ];

        for (final background in surfaces) {
          final foreground = Color.alphaBlend(context.appTextMuted, background);
          final text = foreground.computeLuminance() + 0.05;
          final surface = background.computeLuminance() + 0.05;

          expect(
            dark ? text / surface : surface / text,
            greaterThanOrEqualTo(4.5),
            reason: '$name ${theme.brightness} on $background',
          );
        }
      }
    }
  });
}
