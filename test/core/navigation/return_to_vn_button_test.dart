import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/navigation/router.dart';
import 'package:visual_novel_observatory/core/widgets/app_pagination.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_character.dart';
import 'package:visual_novel_observatory/vn/models/vn_developer.dart';
import 'package:visual_novel_observatory/vn/models/vn_staff.dart';
import 'package:visual_novel_observatory/vn/models/vn_voice_actor.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/vn_character_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/vn/screens/catalog/catalog_profile_screen.dart';
import 'package:visual_novel_observatory/vn/widgets/developers_section.dart';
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

    const character = VnCharacter(id: 'c1', name: 'Sample character');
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
                const DevelopersSection(
                  developers: [VnDeveloper(id: 'p1', name: 'Sample Studio')],
                ),
                TextButton(
                  onPressed: () => context.push(
                    '/catalog-profile',
                    extra: const VoiceActorProfileTarget('s1'),
                  ),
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
                  onPressed: () => context.push(
                    '/character',
                    extra: const VnVoiceActorAssociation(character: character),
                  ),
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
        for (final route in goRouter.configuration.routes.whereType<GoRoute>())
          if (const {
            '/character',
            '/catalog-profile',
            '/catalog',
            '/catalog-works',
          }.contains(route.path))
            route,
      ],
    );
    addTearDown(router.dispose);
    addTearDown(scroll.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWithBuild((_, _) => SettingsState()),
          vnCharacterProvider.overrideWith((_, _) async => character),
          visibleCharacterAppearancesProvider.overrideWith(
            (_, _) async => [
              for (var i = 1; i <= 20; i++)
                VnCharacterVn(id: 'v$i', title: 'Novel $i'),
            ],
          ),
          novelCreditsProvider.overrideWith(
            (_, _) async => const VnCredits(
              voices: [
                VnVoiceActorAssociation(
                  character: character,
                  staff: VnStaff(id: 's1', name: 'Actor'),
                ),
              ],
            ),
          ),
          catalogProfileProvider.overrideWith(
            (_, target) async => target.kind == CatalogKind.producer
                ? const CatalogEntry(id: 'p1', name: 'Sample Studio')
                : const CatalogEntry(id: 's1', name: 'Actor'),
          ),
          catalogDirectoryProvider.overrideWith(
            (ref, request) async => (
              entries: [
                for (var i = 1; i <= 20; i++)
                  CatalogEntry(id: 'c$i', name: 'Character $i'),
              ],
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
    await tester.tap(find.text('Sample Studio'));
    await tester.pumpAndSettle();
    expect(find.text('Developer'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Developer')).dy,
      greaterThan(tester.getCenter(find.text('Sample Studio')).dy),
    );
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open staff directly'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Voice actor'), findsOneWidget);
    expect(find.byTooltip('Back to visual novel'), findsNothing);

    final actorBar = find.byType(AppBar);
    expect(find.text('Voice actor'), findsOneWidget);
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
    expect(find.text('Character'), findsOneWidget);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;

    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(ReturnToVnButton)).dy -
          tester.getBottomLeft(find.byType(ExpansionTile).last).dy,
      greaterThanOrEqualTo(24),
    );
    position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novel 1'));
    await tester.pumpAndSettle();
    final actor = find.widgetWithText(ListTile, 'Actor');
    final header = find.widgetWithText(ListTile, 'Novel 1');
    final open = find.widgetWithText(ListTile, 'Open visual novel');

    expect(tester.getTopLeft(actor).dy, tester.getBottomLeft(header).dy);
    expect(tester.getBottomLeft(actor).dy, tester.getTopLeft(open).dy);
    expect(
      Material.of(tester.element(actor)),
      same(Material.of(tester.element(open))),
    );
    await tester.tap(actor);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Voice actor'), findsOneWidget);

    await tester.tap(find.text('Voiced characters'));
    await tester.pumpAndSettle();

    void expectCharacterSearchBelowControls(double bottom) {
      final field = tester.getRect(find.byType(TextField));

      expectPaginationAlignedWithReturnButton(tester);
      expect(field.bottom, bottom - 8);
      for (final control in [AppPagination, ReturnToVnButton]) {
        expect(
          tester.getRect(find.byType(control)).bottom,
          lessThan(field.top),
        );
      }
    }

    expect(find.text('Voiced characters'), findsOneWidget);
    expect(find.text('Actor'), findsOneWidget);
    expectCharacterSearchBelowControls(844 - 34);
    tester.view.physicalSize = const Size(844, 390);
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    tester.view.padding = const FakeViewPadding();
    await tester.pumpAndSettle();
    expect(find.byType(AppPagination), findsNothing);
    expect(find.byTooltip('Back to visual novel'), findsNothing);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.viewInsets = const FakeViewPadding(bottom: 286);
    await tester.pumpAndSettle();
    expectCharacterSearchBelowControls(844 - 286);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1400));
    await tester.pumpAndSettle();
    expectCharacterSearchBelowControls(844 - 286);
    expect(
      tester.getTopLeft(find.byType(AppPagination)).dy -
          tester
              .getBottomLeft(find.widgetWithText(ListTile, 'Character 20'))
              .dy,
      closeTo(24, 0.1),
    );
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
