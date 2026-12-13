import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/app_refresh_indicator.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets(
      'pulling on ${platform.name} reveals a ring below the app bar',
      (
        tester,
      ) async {
        final refreshing = Completer<void>();
        final haptics = <Object?>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        var refreshCount = 0;
        const topInset = 59.0;

        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }

          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: platform),
            home: MediaQuery(
              data: const MediaQueryData(
                padding: EdgeInsets.only(top: topInset),
              ),
              child: Scaffold(
                body: AppRefreshIndicator(
                  onRefresh: () {
                    refreshCount++;
                    return refreshing.future;
                  },
                  builder: (physics, refreshSliver) => CustomScrollView(
                    physics: physics,
                    slivers: [
                      const SliverAppBar(
                        floating: true,
                        title: Text('Feed'),
                      ),
                      refreshSliver,
                      const SliverToBoxAdapter(
                        child: SizedBox(height: 60, child: Text('Novel')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        final appBar = find.byType(AppBar);
        final ring = find.byType(CircularProgressIndicator);
        final novel = find.text('Novel');
        final initialBottom = tester.getRect(appBar).bottom;
        final initialNovelTop = tester.getTopLeft(novel).dy;

        expect(initialBottom, greaterThan(topInset));
        expect(ring, findsNothing);

        final gesture = await tester.startGesture(const Offset(200, 190));
        await gesture.moveBy(const Offset(0, 32));
        await tester.pump();
        expect(ring, findsOneWidget);
        final faded = find
            .ancestor(of: ring, matching: find.byType(Opacity))
            .first;
        expect(tester.widget<Opacity>(faded).opacity, inExclusiveRange(0, 1));
        expect(tester.getRect(appBar).bottom, initialBottom);
        expect(tester.getTopLeft(novel).dy, greaterThan(initialNovelTop));

        await gesture.up();
        await tester.pumpAndSettle();
        expect(refreshCount, 0);
        expect(haptics, isEmpty);
        expect(ring, findsNothing);

        final pull = await tester.startGesture(const Offset(200, 190));
        await pull.moveBy(const Offset(0, 125));
        await tester.pump();
        expect(tester.getTopLeft(novel).dy - initialNovelTop, greaterThan(96));
        expect(haptics, isEmpty);
        await pull.up();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(refreshCount, 1);
        expect(haptics, ['HapticFeedbackType.mediumImpact']);
        expect(tester.getTopLeft(novel).dy - initialNovelTop, 96);
        final background = find
            .ancestor(of: ring, matching: find.byType(ColoredBox))
            .first;

        expect(
          tester.widget<ColoredBox>(background).color,
          Theme.of(tester.element(ring)).scaffoldBackgroundColor,
        );
        expect(tester.getRect(appBar).bottom, initialBottom);
        expect(tester.getTopLeft(ring).dy, greaterThan(initialBottom));
        expect(
          tester.getRect(ring).bottom,
          lessThan(tester.getTopLeft(novel).dy),
        );

        refreshing.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        expect(
          tester.getTopLeft(novel).dy - initialNovelTop,
          inExclusiveRange(0, 96),
        );
        await tester.pumpAndSettle();

        expect(haptics, hasLength(1));
        expect(ring, findsNothing);
        expect(tester.getTopLeft(novel).dy, initialNovelTop);
      },
    );
  }
}
