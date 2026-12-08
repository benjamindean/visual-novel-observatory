import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/vn/widgets/synopsis_section.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets(
    'short multiline synopses do not silently lose their last lines',
    (
      tester,
    ) async {
      const description = 'One\nTwo\nThree\nFour\nFive\nSix\nSeven';

      await tester.pumpWidget(
        testMaterialApp(const SynopsisSection(description: description)),
      );

      final paragraph = find.text(description);

      expect(tester.getSize(paragraph).height, greaterThan(100));
      expect(find.text('Show more'), findsNothing);
    },
  );

  testWidgets('expansion uses one paragraph and still hides story spoilers', (
    tester,
  ) async {
    final description =
        '${List.filled(8, 'A story about a distant world.').join(' ')}'
        ' [spoiler]Hidden ending[/spoiler]';

    await tester.pumpWidget(
      testMaterialApp(
        SizedBox(
          width: 300,
          child: SingleChildScrollView(
            child: SynopsisSection(description: description),
          ),
        ),
      ),
    );

    final collapsedHeight = tester.getSize(find.byType(SynopsisSection)).height;

    expect(find.text('Hidden ending'), findsNothing);
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(SynopsisSection)).height,
      greaterThan(collapsedHeight),
    );
    expect(find.text('Hidden ending'), findsNothing);
    expect(find.text('Spoiler (Tap to reveal)'), findsOneWidget);

    await tester.tap(find.text('Spoiler (Tap to reveal)'));
    await tester.pumpAndSettle();
    expect(find.text('Hidden ending'), findsOneWidget);
  });
}
