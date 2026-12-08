import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/utils/share_utils.dart';

void main() {
  testWidgets('sharing gives light feedback and supplies a popover origin', (
    tester,
  ) async {
    final events = <String>[];
    Map<dynamic, dynamic>? shared;
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final messenger = tester.binding.defaultBinaryMessenger;

    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        events.add(call.arguments as String);
      }

      return null;
    });
    messenger.setMockMethodCallHandler(channel, (call) async {
      events.add(call.method);
      shared = call.arguments as Map<dynamic, dynamic>;

      return 'dev.fluttercommunity.plus/share/unavailable';
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      messenger.setMockMethodCallHandler(channel, null);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => shareText(context, 'https://example.test/novel'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.share));
    await tester.pump();
    expect(events, ['HapticFeedbackType.lightImpact', 'share']);
    expect(shared?['text'], 'https://example.test/novel');
    expect(shared?['originWidth'], greaterThan(0));
    expect(shared?['originHeight'], greaterThan(0));
  });
}
