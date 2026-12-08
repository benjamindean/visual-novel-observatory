import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/providers/vn_cover_palette_provider.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_detail_palette_theme.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('cover palette completion preserves scroll position', (
    tester,
  ) async {
    final palette = Completer<VnCoverPalette>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () =>
                TestSettingsNotifier(SettingsState(useCoverColorScheme: true)),
          ),
          vnCoverPaletteProvider.overrideWith((ref, url) => palette.future),
        ],
        child: testMaterialApp(
          VnDetailPaletteTheme(
            vn: const VisualNovel(
              id: 'v1',
              title: 'Novel',
              imageUrl: 'https://example.test/cover.png',
            ),
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: 40,
              itemBuilder: (_, index) => ListTile(title: Text('Row $index')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    scroll.position.jumpTo(500);
    await tester.pump();

    final gesture = await tester.startGesture(const Offset(250, 300));
    await gesture.moveBy(const Offset(0, -40));
    await gesture.moveBy(const Offset(0, -55));
    await tester.pump(const Duration(milliseconds: 16));
    final offsetBefore = scroll.position.pixels;

    palette.complete(
      const VnCoverPalette(
        primary: Colors.blue,
        secondary: Colors.teal,
        tertiary: Colors.orange,
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));

    expect(
      tester.state<ScrollableState>(find.byType(Scrollable)),
      same(scroll),
    );
    expect(scroll.position.pixels, offsetBefore);

    for (final delta in [32.0, -32.0, 32.0, -32.0]) {
      final previous = scroll.position.pixels;

      await gesture.moveBy(Offset(0, delta));
      await tester.pump(const Duration(milliseconds: 16));

      expect(scroll.position.pixels, closeTo(previous - delta, 1));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(scroll.position.pixels, greaterThan(0));
  });
}
