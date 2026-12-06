import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/vn/widgets/detail_cover_fade.dart';

void main() {
  testWidgets('cover gradient matches the old mask over the page background', (
    tester,
  ) async {
    const background = Color(0xff161c2e);
    const cover = ColoredBox(color: Color(0xffdb8954));
    const capture = ValueKey('cover comparison');

    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: capture,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 40,
                  height: 100,
                  child: ColoredBox(
                    color: background,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: oldCoverMask,
                      child: cover,
                    ),
                  ),
                ),
                SizedBox(
                  width: 40,
                  height: 100,
                  child: ColoredBox(
                    color: background,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        cover,
                        DetailCoverFade(backgroundColor: background),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(capture),
    );

    final image = await tester.runAsync(boundary.toImage);

    expect(image, isNotNull);
    final bytes = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    image!.dispose();
    expect(bytes, isNotNull);

    for (final y in [20, 50, 70, 90, 99]) {
      final left = (y * 80 + 20) * 4;
      final right = (y * 80 + 60) * 4;

      for (var channel = 0; channel < 4; channel++) {
        expect(
          bytes!.getUint8(left + channel),
          closeTo(bytes.getUint8(right + channel), 2),
        );
      }
    }
  });
}

ui.Shader oldCoverMask(Rect rect) => const LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Colors.black, Colors.transparent],
  stops: [0.5, 0.98],
).createShader(rect);
