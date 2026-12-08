import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/app_bottom_sheet.dart';
import 'package:visual_novel_observatory/core/widgets/app_empty_state.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/vn/screens/catalog/widgets/catalog_page_view.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_quote_list.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_quote_tile.dart';
import 'package:visual_novel_observatory/vn/screens/vn_staff_credits/vn_staff_credits_screen.dart';

import '../../helpers/test_harness.dart';

void main() {
  for (final quotes in [true, false]) {
    testWidgets(
      '${quotes ? 'quotes' : 'staff'} empty sheet centers its message',
      (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              novelQuotesProvider.overrideWith(
                (ref, request) async => (entries: <VnQuote>[], hasMore: false),
              ),
              novelCreditsProvider.overrideWith(
                (ref, id) async => const VnCredits(),
              ),
            ],
            child: testMaterialApp(
              AppListSheet(
                title: quotes ? 'Quotes' : 'Staff credits',
                child: quotes
                    ? const VnQuoteList(vnId: 'v1')
                    : const VnStaffCreditsList(vnId: 'v1'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final message = tester.getRect(
          find.text(quotes ? 'No quotes listed.' : 'No staff credits listed.'),
        );
        final icon = tester.getRect(
          find.byIcon(
            quotes ? Icons.format_quote_rounded : Icons.people_outline_rounded,
          ),
        );
        final area = tester.getRect(find.byType(AppEmptyState));

        expect(icon.center.dx, closeTo(area.center.dx, 0.1));
        expect(message.center.dx, closeTo(icon.center.dx, 0.1));
        expect(message.top, greaterThan(icon.bottom));
        expect((icon.top + message.bottom) / 2, closeTo(area.center.dy, 0.1));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('empty catalog supports sliver layout and large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      testMaterialApp(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: CatalogPageView<String>(
            result: const AsyncData((entries: <String>[], hasMore: false)),
            page: 1,
            onPageChanged: (_) {},
            onRetry: () {},
            itemBuilder: (_, item) => Text(item),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
    await tester.ensureVisible(find.text('No results on this page.'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('quotes build lazily and reset the page when the novel changes', (
    tester,
  ) async {
    final requests = <(String, int)>[];
    final container = ProviderContainer.test(
      overrides: [
        novelQuotesProvider.overrideWith((ref, request) async {
          requests.add(request);

          return (
            entries: List.generate(
              100,
              (index) =>
                  VnQuote(id: 'q$index', quote: 'Quote $index', score: 1),
            ),
            hasMore: true,
          );
        }),
      ],
    );

    Future<void> showNovel(String id) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: testMaterialApp(VnQuoteList(vnId: id)),
        ),
      );
      await tester.pumpAndSettle();
    }

    await showNovel('v1');
    expect(find.byType(VnQuoteTile).evaluate().length, lessThan(100));
    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(requests.last, ('v1', 2));
    await showNovel('v2');
    expect(requests.last, ('v2', 1));
    expect(find.text('Page 1'), findsOneWidget);
  });
}
