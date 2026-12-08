import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/app_bottom_sheet.dart';

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('sheet drags schedule frames on $platform and return to idle', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await openSheet(tester);
      final sheet = find.text('Drag sheet');
      final initialPosition = tester.getCenter(sheet);

      for (var attempt = 0; attempt < 3; attempt++) {
        final drag = await tester.startGesture(initialPosition);

        await drag.moveBy(const Offset(0, 20));
        await tester.pump();
        await drag.moveBy(const Offset(0, 60));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.getCenter(sheet).dy, greaterThan(initialPosition.dy));
        expect(
          tester.binding.hasScheduledFrame,
          platform == TargetPlatform.iOS,
        );

        await drag.moveBy(const Offset(0, -20));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await drag.up();
        await tester.pumpAndSettle();
        expect(tester.getCenter(sheet), initialPosition);
        expect(tester.binding.hasScheduledFrame, isFalse);
      }

      // Flutter still owns the gesture and dismisses a sufficiently long drag.
      await tester.drag(sheet, const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'sheet scheduler stops when inactive and after drag cancellation',
    (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await openSheet(tester);
      final drag = await tester.startGesture(
        tester.getCenter(find.text('Drag sheet')),
      );

      await drag.moveBy(const Offset(0, 20));
      await tester.pump();
      await drag.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);

      await drag.cancel();
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets('sheet scheduler respects TickerMode and disposes mid-drag', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final enabled = ValueNotifier(true);
    addTearDown(enabled.dispose);
    await openSheet(tester, enabled: enabled);
    final drag = await tester.startGesture(
      tester.getCenter(find.text('Drag sheet')),
    );

    await drag.moveBy(const Offset(0, 20));
    await tester.pump();
    await drag.moveBy(const Offset(0, 60));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    enabled.value = false;
    await tester.pump();
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);

    enabled.value = true;
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await drag.cancel();
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });
}

Future<void> openSheet(
  WidgetTester tester, {
  ValueNotifier<bool>? enabled,
}) async {
  final app = MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showAppBottomSheet<void>(
            context,
            builder: (context) => const SizedBox(
              height: 300,
              child: Center(child: Text('Drag sheet')),
            ),
          ),
          child: const Text('Open sheet'),
        ),
      ),
    ),
  );

  await tester.pumpWidget(
    enabled == null
        ? app
        : ValueListenableBuilder<bool>(
            valueListenable: enabled,
            child: app,
            builder: (context, value, child) => TickerMode(
              enabled: value,
              child: child!,
            ),
          ),
  );
  await tester.tap(find.text('Open sheet'));
  await tester.pumpAndSettle();
  expect(tester.binding.hasScheduledFrame, isFalse);
}
