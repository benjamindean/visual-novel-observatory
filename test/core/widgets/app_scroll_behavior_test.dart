import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/app_scroll_behavior.dart';

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('schedules drag frames only on $platform, then becomes idle', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await tester.pumpWidget(scrollHarness());
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);

      final drag = await tester.startGesture(const Offset(200, 300));

      await drag.moveBy(const Offset(0, -100));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        tester.binding.hasScheduledFrame,
        platform == TargetPlatform.iOS,
      );

      await drag.up();
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('stops scheduling when the app becomes inactive', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(scrollHarness());
    await tester.pumpAndSettle();

    final drag = await tester.startGesture(const Offset(200, 300));

    await drag.moveBy(const Offset(0, -100));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await drag.cancel();
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('horizontal scrolling uses the same scheduling policy', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(scrollHarness(axis: Axis.horizontal));
    await tester.pumpAndSettle();

    final drag = await tester.startGesture(const Offset(200, 300));

    await drag.moveBy(const Offset(-100, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await drag.up();
    await tester.pumpAndSettle();
  });

  testWidgets('removing the route disposes an active scheduler', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(scrollHarness());
    await tester.pumpAndSettle();

    final drag = await tester.startGesture(const Offset(200, 300));

    await drag.moveBy(const Offset(0, -100));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await drag.cancel();
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ending a nested carousel drag keeps the parent drag active', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const AppScrollBehavior(),
        home: Scaffold(
          body: ListView(
            physics: const ClampingScrollPhysics(),
            children: [
              SizedBox(
                height: 240,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  itemExtent: 100,
                  itemCount: 20,
                  itemBuilder: (context, index) => Text('Card $index'),
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final vertical = await tester.startGesture(const Offset(200, 400));

    await vertical.moveBy(const Offset(0, -60));
    await tester.pump();

    final horizontal = await tester.startGesture(
      const Offset(200, 100),
      pointer: 2,
    );

    await horizontal.moveBy(const Offset(-60, 0));
    await tester.pump();
    await horizontal.up();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    await vertical.cancel();
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('muted routes do not schedule frames or resume a finished drag', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final enabled = ValueNotifier(true);
    addTearDown(enabled.dispose);

    await tester.pumpWidget(
      ValueListenableBuilder<bool>(
        valueListenable: enabled,
        child: scrollHarness(),
        builder: (context, value, child) => TickerMode(
          enabled: value,
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final drag = await tester.startGesture(const Offset(200, 300));

    await drag.moveBy(const Offset(0, -100));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    enabled.value = false;
    await tester.pump();
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);

    await drag.cancel();
    enabled.value = true;
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('modal sheet lists inherit the scheduling policy', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(scrollHarness());
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold));

    showModalBottomSheet<void>(
      context: context,
      builder: (context) => ListView.builder(
        physics: const ClampingScrollPhysics(),
        itemExtent: 60,
        itemCount: 100,
        itemBuilder: (context, index) => Text('Sheet row $index'),
      ),
    );
    await tester.pumpAndSettle();

    final drag = await tester.startGesture(const Offset(200, 500));

    await drag.moveBy(const Offset(0, -100));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await drag.up();
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
  testWidgets('page views inherit the policy and settle after a drag', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const AppScrollBehavior(),
        home: Scaffold(
          body: PageView(
            children: const [Text('First page'), Text('Second page')],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final drag = await tester.startGesture(const Offset(200, 300));

    await drag.moveBy(const Offset(-100, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await drag.cancel();
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}

Widget scrollHarness({Axis axis = Axis.vertical}) {
  return MaterialApp(
    scrollBehavior: const AppScrollBehavior(),
    home: Scaffold(
      body: ListView.builder(
        scrollDirection: axis,
        physics: const ClampingScrollPhysics(),
        itemExtent: 60,
        itemCount: 100,
        itemBuilder: (context, index) => Text('Row $index'),
      ),
    ),
  );
}
