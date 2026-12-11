import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/app_refresh_indicator.dart';

void main() {
  testWidgets('keeps the refresh spinner below a screen cutout', (
    tester,
  ) async {
    final refreshing = Completer<void>();
    const topInset = 59.0;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(top: topInset)),
          child: Scaffold(
            body: AppRefreshIndicator(
              onRefresh: () => refreshing.future,
              child: ListView(physics: const AlwaysScrollableScrollPhysics()),
            ),
          ),
        ),
      ),
    );

    final indicator = tester.state<RefreshIndicatorState>(
      find.byType(RefreshIndicator),
    );
    unawaited(indicator.show());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      tester.getTopLeft(find.byType(RefreshProgressIndicator)).dy,
      greaterThanOrEqualTo(topInset),
    );

    refreshing.complete();
    await tester.pumpAndSettle();
  });
}
