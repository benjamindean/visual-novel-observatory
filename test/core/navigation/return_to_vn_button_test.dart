import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/widgets/app_pagination.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/vn/screens/catalog/catalog_directory_screen.dart';
import 'package:visual_novel_observatory/vn/screens/catalog/catalog_profile_screen.dart';
import 'package:visual_novel_observatory/vn/screens/catalog/catalog_works_screen.dart';
import 'package:visual_novel_observatory/vn/widgets/return_to_vn_button.dart';

void main() {
  testWidgets('returns through discovery pages to the original VN', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.viewPadding = const FakeViewPadding(bottom: 34);
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.reset);

    final scroll = ScrollController();
    final vnList = GlobalKey();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => context.push('/detail'),
                  child: const Text('Open VN'),
                ),
                TextButton(
                  onPressed: () => context.push('/voice'),
                  child: const Text('Open staff directly'),
                ),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/detail',
          name: vnDetailRouteName,
          builder: (context, state) => Scaffold(
            appBar: AppBar(
              actions: [
                IconButton(
                  tooltip: 'Open character',
                  icon: const Icon(Icons.person),
                  onPressed: () => context.push('/character'),
                ),
              ],
            ),
            body: ListView.builder(
              key: vnList,
              controller: scroll,
              itemCount: 40,
              itemBuilder: (_, index) => ListTile(title: Text('Row $index')),
            ),
          ),
        ),
        GoRoute(
          path: '/character',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/voice'),
              child: const Text('Open actor'),
            ),
          ),
        ),
        GoRoute(
          path: '/voice',
          builder: (context, state) => const CatalogProfileScreen(
            target: (kind: CatalogKind.staff, id: 's1'),
            isVoiceActor: true,
          ),
        ),
        GoRoute(
          path: '/catalog',
          builder: (context, state) => CatalogDirectoryScreen(
            target: state.extra as CatalogDirectoryTarget,
          ),
        ),
        GoRoute(
          path: '/catalog-works',
          builder: (context, state) =>
              CatalogWorksScreen(request: state.extra as CatalogWorksTarget),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(scroll.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogProfileProvider.overrideWith(
            (ref, target) async => const CatalogEntry(id: 's1', name: 'Actor'),
          ),
          catalogDirectoryProvider.overrideWith(
            (ref, request) async => (
              entries: const [CatalogEntry(id: 'c1', name: 'Character')],
              nextPage: 2,
            ),
          ),
          catalogWorksProvider.overrideWith(
            (ref, request) async => (
              entries: const [VisualNovel(id: 'v1', title: 'Credited novel')],
              hasMore: request.$2 == 1,
            ),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: ThemeData(platform: TargetPlatform.iOS),
        ),
      ),
    );
    await tester.tap(find.text('Open staff directly'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Voice actor'), findsOneWidget);
    expect(find.byTooltip('Back to visual novel'), findsNothing);

    final actorBar = find.byType(AppBar);
    final actorTitle = find.byWidget(tester.widget<AppBar>(actorBar).title!);
    final mic = find.descendant(
      of: actorBar,
      matching: find.byIcon(Icons.mic_none_rounded),
    );
    final name = find.descendant(of: actorBar, matching: find.text('Actor'));

    expect(
      tester.getCenter(actorTitle).dx,
      closeTo(tester.getCenter(actorBar).dx, 1),
    );
    expect(tester.getCenter(mic).dy, closeTo(tester.getCenter(name).dy, 1));

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open VN'));
    await tester.pumpAndSettle();
    scroll.jumpTo(500);
    await tester.pumpAndSettle();
    final originalList = vnList.currentContext;

    await tester.tap(find.byTooltip('Open character'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open actor'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Voice actor'), findsOneWidget);

    await tester.tap(find.text('Voiced characters'));
    await tester.pumpAndSettle();
    expectPaginationAlignedWithReturnButton(tester);

    tester.view.viewInsets = const FakeViewPadding(bottom: 286);
    tester.view.padding = const FakeViewPadding();
    await tester.pumpAndSettle();
    expectPaginationAlignedWithReturnButton(tester);

    tester.view.resetViewInsets();
    tester.view.padding = const FakeViewPadding(bottom: 34);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Credited visual novels'));
    await tester.pumpAndSettle();
    final returnButton = find.byType(FloatingActionButton);

    expect(returnButton, findsOneWidget);
    expect(find.byTooltip('Back to visual novel'), findsOneWidget);
    expect(tester.getSize(returnButton).height, lessThanOrEqualTo(48));
    expect(
      find.descendant(
        of: returnButton,
        matching: find.byIcon(Icons.arrow_back_rounded),
      ),
      findsOneWidget,
    );

    expectPaginationAlignedWithReturnButton(tester);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2'), findsOneWidget);
    expectPaginationAlignedWithReturnButton(tester);

    await tester.tap(returnButton);
    await tester.pumpAndSettle();

    expect(vnList.currentContext, same(originalList));
    expect(scroll.offset, 500);
    expect(find.byTooltip('Voice actor'), findsNothing);
    expect(
      router.routerDelegate.currentConfiguration.last.route.name,
      vnDetailRouteName,
    );
  });
}

void expectPaginationAlignedWithReturnButton(WidgetTester tester) {
  final pagination = tester.getRect(find.byType(AppPagination));
  final returnButton = tester.getRect(find.byType(FloatingActionButton));

  expect(pagination.center.dy, closeTo(returnButton.center.dy, 0.1));
  expect(pagination.right, lessThan(returnButton.left));
}
