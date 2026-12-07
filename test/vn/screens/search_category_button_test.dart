import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/vn/providers/search_category_providers.dart';
import 'package:visual_novel_observatory/vn/screens/search/widgets/search_category_button.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('category rows align with the sheet header in $direction', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final container = ProviderContainer.test();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (context, child) => Directionality(
              textDirection: direction,
              child: child!,
            ),
            home: const Scaffold(body: SearchCategoryButton()),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Search settings'));
      await tester.pumpAndSettle();
      final heading = tester.getRect(find.text('Search for'));

      for (final tile in find.byType(ListTile).evaluate()) {
        final title = tester.getRect(
          find.descendant(
            of: find.byWidget(tile.widget),
            matching: find.byType(Text),
          ),
        );

        expect(
          direction == TextDirection.ltr ? title.left : title.right,
          direction == TextDirection.ltr ? heading.left : heading.right,
        );
      }

      expect(
        tester.getCenter(find.byIcon(Icons.check_rounded)).dx,
        tester.getCenter(find.byIcon(Icons.close_rounded)).dx,
      );

      await tester.tap(find.text('Characters'));
      await tester.pumpAndSettle();
      expect(container.read(searchCategoryProvider), SearchCategory.characters);
      expect(find.text('Search for'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
