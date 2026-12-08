import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/api/network_notice_provider.dart';
import 'package:visual_novel_observatory/core/utils/error_utils.dart';
import 'package:visual_novel_observatory/core/widgets/app_notice_host.dart';
import 'package:visual_novel_observatory/core/widgets/app_toast.dart';

void main() {
  testWidgets(
    'toasts clear the safe area and leave floating navigation usable',
    (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var navigations = 0;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: const EdgeInsets.only(top: 59, bottom: 34),
                viewPadding: const EdgeInsets.only(top: 59, bottom: 34),
              ),
              child: AppNoticeHost(child: child!),
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => Stack(
                  children: [
                    Center(
                      child: TextButton(
                        onPressed: () => showAppToast(context, 'Saved changes'),
                        child: const Text('Show notice'),
                      ),
                    ),
                    Positioned(
                      bottom: 34,
                      left: 0,
                      right: 0,
                      child: NavigationBar(
                        onDestinationSelected: (_) => navigations++,
                        destinations: const [
                          NavigationDestination(
                            icon: Icon(Icons.home),
                            label: 'Home',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.search),
                            label: 'Search',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Show notice'));
      await tester.pumpAndSettle();
      final message = tester.getRect(find.text('Saved changes'));

      expect(message.top, greaterThanOrEqualTo(59));
      expect(
        message.bottom,
        lessThan(tester.getTopLeft(find.byType(NavigationBar)).dy),
      );
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(navigations, 1);

      await tester.tap(find.text('Show notice'));
      await tester.pumpAndSettle();
      expect(find.text('Saved changes'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.text('Saved changes'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('connection notice announces once and can be dismissed', (
    tester,
  ) async {
    final container = ProviderContainer.test();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(accessibleNavigation: true),
            child: AppNoticeHost(child: child!),
          ),
          home: const Scaffold(body: Text('Page')),
        ),
      ),
    );
    container.read(networkNoticeProvider.notifier).reportFailure();
    await tester.pump(NetworkNoticeNotifier.noticeDelay);
    await tester.pumpAndSettle();
    expect(find.text(vndbConnectionMessage), findsOneWidget);

    container.read(networkNoticeProvider.notifier).reportFailure();
    await tester.pump(const Duration(seconds: 10));
    expect(find.text(vndbConnectionMessage), findsOneWidget);
    expect(
      tester
          .widgetList<Semantics>(find.byType(Semantics))
          .any(
            (widget) => widget.properties.liveRegion == true,
          ),
      isTrue,
    );
    await tester.tap(find.byTooltip('Dismiss notification'));
    await tester.pumpAndSettle();
    expect(find.text(vndbConnectionMessage), findsNothing);

    container.read(networkNoticeProvider.notifier).reportResponse();
    container.read(networkNoticeProvider.notifier).reportFailure();
    await tester.pump(NetworkNoticeNotifier.noticeDelay);
    await tester.pumpAndSettle();
    expect(find.text(vndbConnectionMessage), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    // Toastification releases dismissed items after its exit-animation delay.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });
}
