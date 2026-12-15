import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/auth/providers/auth_provider.dart';
import 'package:visual_novel_observatory/core/widgets/app_scroll_behavior.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_character.dart';
import 'package:visual_novel_observatory/vn/models/vn_developer.dart';
import 'package:visual_novel_observatory/vn/models/vn_relation.dart';
import 'package:visual_novel_observatory/vn/models/vn_release.dart';
import 'package:visual_novel_observatory/vn/providers/vn_releases_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_detail_scaffold.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_relations_section.dart';
import 'package:visual_novel_observatory/vn/utils/image_cache_size.dart';
import 'package:visual_novel_observatory/vn/widgets/detail_header.dart';
import 'package:visual_novel_observatory/vn/widgets/synopsis_section.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('pulling down zooms the cover until the scroll bounces back', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 580));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const coverUrl = 'https://example.test/overscroll-cover.png';
    tester.view.padding = FakeViewPadding(
      top: 24 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetPadding);

    const provider = CachedNetworkImageProvider(
      coverUrl,
      maxHeight: coverImageMaxHeightDiskCache,
      maxWidth: coverImageMaxWidthDiskCache,
    );
    final image = await tester.runAsync(
      () => createTestImage(width: 20, height: 8, cache: false),
    );

    imageCache.putIfAbsent(
      provider,
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image!)),
      ),
    );
    addTearDown(() => imageCache.evict(provider));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(ScrollTestAuthNotifier.new),
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
          novelCastProvider.overrideWith((ref, id) async => const []),
          vnReleasesProvider.overrideWith((ref, id) async => const []),
          vnUpcomingReleasesProvider.overrideWith((ref, id) async => const []),
        ],
        child: const MaterialApp(
          scrollBehavior: AppScrollBehavior(),
          home: VnDetailScaffold(
            vn: VisualNovel(id: 'v17', title: 'Novel', imageUrl: coverUrl),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final cover = find.descendant(
      of: find.byType(DetailHeader),
      matching: find.byType(RawImage),
    );
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    final restingCover = tester.getRect(cover);
    final drag = await tester.startGesture(const Offset(160, 160));

    await drag.moveBy(const Offset(0, 40));
    await drag.moveBy(const Offset(0, 90));
    await tester.pump();

    final stretchedCover = tester.getRect(cover);

    expect(scroll.position.pixels, lessThan(-20));
    expect(stretchedCover.topLeft, restingCover.topLeft);
    expect(stretchedCover.width, restingCover.width);
    expect(
      stretchedCover.height,
      closeTo(restingCover.height - scroll.position.pixels, 0.1),
    );
    expect(tester.widget<RawImage>(cover).fit, BoxFit.cover);

    await drag.up();
    await tester.pumpAndSettle();

    expect(scroll.position.pixels, closeTo(0, 0.1));
    expect(tester.getRect(cover), restingCover);
    expect(restingCover.top, 0);

    final statusBar = find
        .descendant(
          of: find.byType(AppBar),
          matching: find.byType(Material),
        )
        .first;

    expect(tester.getSize(statusBar).height, 24);
    expect(tester.widget<Material>(statusBar).color, Colors.transparent);
    scroll.position.jumpTo(120);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Material>(statusBar).color,
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
    );
  });

  testWidgets(
    'the release row stays in place when characters load mid-drag',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 580));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final cast = Completer<List<VnCharacter>>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(ScrollTestAuthNotifier.new),
            settingsProvider.overrideWith(
              () => TestSettingsNotifier(SettingsState()),
            ),
            novelCastProvider.overrideWith((ref, id) => cast.future),
            vnReleasesProvider.overrideWith(
              (ref, id) async => const [VnRelease(id: 'r1', title: 'Release')],
            ),
            vnUpcomingReleasesProvider.overrideWith(
              (ref, id) async => const [],
            ),
          ],
          child: const MaterialApp(
            scrollBehavior: AppScrollBehavior(),
            home: VnDetailScaffold(
              vn: VisualNovel(id: 'v17', title: 'Novel'),
            ),
          ),
        ),
      );
      await tester.pump();

      final release = find.text('1 release');
      final scrollable = find.byType(Scrollable).first;

      await tester.scrollUntilVisible(
        release.hitTestable(),
        80,
        scrollable: scrollable,
      );

      final drag = await tester.startGesture(const Offset(160, 400));

      await drag.moveBy(const Offset(0, -55));
      await tester.pump(const Duration(milliseconds: 16));

      expect(find.text('Loading characters'), findsOneWidget);
      expect(release.hitTestable(), findsOneWidget);

      final releaseOffset = tester.getTopLeft(release).dy;

      cast.complete(const [VnCharacter(id: 'c1', name: 'Character One')]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      expect(find.text('Character One'), findsOneWidget);
      expect(
        tester.getTopLeft(release).dy,
        closeTo(releaseOffset, 1),
      );
      await drag.up();
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'short VN scroll reversals defer lower sections and expansions survive',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await tester.binding.setSurfaceSize(const Size(390, 460));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var castRequests = 0;
      var releaseRequests = 0;
      final novel = VisualNovel(
        id: 'v17',
        title: 'Novel with several sections',
        description: List.filled(
          35,
          'An interesting story with enough words to fill several lines.',
        ).join(' '),
        relations: [
          for (var index = 0; index < 8; index++)
            VnRelation(
              relation: 'seq',
              relationOfficial: true,
              vn: VisualNovel(id: 'v${100 + index}', title: 'Novel $index'),
            ),
        ],
        developers: [
          for (var index = 0; index < 12; index++)
            VnDeveloper(
              id: 'p$index',
              name: 'Visual Novel Development Studio $index',
            ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(ScrollTestAuthNotifier.new),
            settingsProvider.overrideWith(
              () => TestSettingsNotifier(SettingsState()),
            ),
            novelCastProvider.overrideWith((ref, id) async {
              castRequests++;
              return const [VnCharacter(id: 'c1', name: 'Character One')];
            }),
            vnReleasesProvider.overrideWith((ref, id) async {
              releaseRequests++;
              return const [VnRelease(id: 'r1', title: 'First release')];
            }),
            vnUpcomingReleasesProvider.overrideWith(
              (ref, id) async => const [],
            ),
          ],
          child: MaterialApp(
            scrollBehavior: const AppScrollBehavior(),
            home: VnDetailScaffold(vn: novel),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewport = find.byType(CustomScrollView);
      final scrollable = find
          .descendant(
            of: viewport,
            matching: find.byType(Scrollable),
          )
          .first;
      final position = tester.state<ScrollableState>(scrollable).position;
      final header = find.byType(DetailHeader);
      final coverHeight = tester.getSize(header).height;
      final drag = await tester.startGesture(const Offset(160, 240));

      await drag.moveBy(const Offset(0, -40));
      await drag.moveBy(const Offset(0, -110));
      await tester.pump(const Duration(milliseconds: 16));

      var headerBuilds = 0;
      final previousRebuildCallback = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        final widget = element.widget;

        if (widget is AppBar ||
            widget is FlexibleSpaceBar ||
            widget is DetailHeader) {
          headerBuilds++;
        }
      };
      try {
        for (final delta in [100.0, -100.0, 100.0, -100.0]) {
          final previous = position.pixels;
          await drag.moveBy(Offset(0, delta));
          await tester.pump(const Duration(milliseconds: 16));

          expect(position.pixels, closeTo(previous - delta, 1));
          expect(tester.getSize(header).height, coverHeight);
        }
      } finally {
        debugOnRebuildDirtyWidget = previousRebuildCallback;
      }

      expect(headerBuilds, 0);

      // End the drag without launching a fling into the lower sections.
      await tester.pump(const Duration(milliseconds: 150));
      await drag.up();
      await tester.pumpAndSettle();

      expect((castRequests, releaseRequests), (0, 0));

      final showMore = find.text('Show more').hitTestable();
      await tester.scrollUntilVisible(showMore, 100, scrollable: scrollable);
      await tester.tap(showMore);
      await tester.pumpAndSettle();

      final synopsis = find.byType(SynopsisSection);
      final expandedState = tester.state(synopsis);
      final expansion = find.descendant(
        of: synopsis,
        matching: find.text(novel.description!),
      );
      final expansionOffset = position.pixels;

      expect(
        tester.widget<Text>(expansion).maxLines,
        isNull,
      );

      await scrollToRelatedWorks(tester, position);

      expect(position.pixels, greaterThan(expansionOffset + 460));
      expect((castRequests, releaseRequests), (1, 1));

      final relations = find.byType(
        VnRelationsSection,
        skipOffstage: false,
      );
      final relationList = find.descendant(
        of: relations,
        matching: find.byType(Scrollable, skipOffstage: false),
        skipOffstage: false,
      );
      final relationScroll = tester.state<ScrollableState>(relationList);

      relationScroll.position.jumpTo(320);
      await tester.pumpAndSettle();

      await tester.dragFrom(const Offset(160, 65), const Offset(0, 280));
      await tester.pumpAndSettle();
      position.jumpTo(expansionOffset);
      await tester.pumpAndSettle();

      expect(tester.state(synopsis), same(expandedState));
      expect(
        tester.widget<Text>(expansion).maxLines,
        isNull,
      );

      expect(relations, findsOneWidget);

      await scrollToRelatedWorks(tester, position);

      expect((castRequests, releaseRequests), (1, 1));
      expect(
        tester.state<ScrollableState>(relationList),
        same(relationScroll),
      );
      expect(tester.state<ScrollableState>(relationList).position.pixels, 320);
    },
  );
}

Future<void> scrollToRelatedWorks(
  WidgetTester tester,
  ScrollPosition position,
) async {
  final relations = find.byType(VnRelationsSection, skipOffstage: false);

  for (
    var index = 0;
    index < 24 && relations.hitTestable().evaluate().isEmpty;
    index++
  ) {
    position.jumpTo(math.min(position.pixels + 350, position.maxScrollExtent));
    await tester.pumpAndSettle();
  }

  expect(relations.hitTestable(), findsOneWidget);
}

class ScrollTestAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async => const AuthState();
}
