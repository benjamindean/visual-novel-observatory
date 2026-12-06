import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/vn/screens/catalog/catalog_profile_screen.dart';
import 'package:visual_novel_observatory/vn/screens/catalog/catalog_works_screen.dart';
import 'package:visual_novel_observatory/vn/widgets/return_to_vn_button.dart';

void main() {
  testWidgets('returns through discovery pages to the original VN', (
    tester,
  ) async {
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
          catalogWorksProvider.overrideWith(
            (ref, target) async =>
                (entries: const <VisualNovel>[], hasMore: false),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.tap(find.text('Open staff directly'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Voice actor'), findsOneWidget);
    expect(find.byTooltip('Back to visual novel'), findsNothing);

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

    await tester.tap(find.text('Credited visual novels'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back to visual novel'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to visual novel'));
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
