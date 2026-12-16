import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/core/api/vndb_client.dart';
import 'package:visual_novel_observatory/core/navigation/router.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/vn_character.dart';
import 'package:visual_novel_observatory/vn/models/vn_voice_actor.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/vn_character_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_core_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';
import 'package:visual_novel_observatory/vn/screens/vn_character/character_screen.dart';
import 'package:visual_novel_observatory/vn/screens/vn_character/widgets/character_profile_portrait.dart';
import 'package:visual_novel_observatory/vn/screens/vn_gallery/vn_gallery_screen.dart';
import 'package:visual_novel_observatory/vn/utils/image_cache_size.dart';
import 'package:visual_novel_observatory/vn/widgets/character_portrait.dart';

import '../../core/api/vndb_client_test.dart' show RecordingHttpClientAdapter;

const _portraitUrl = 'https://example.test/portrait.png';

Future<void> _cachePortrait(
  WidgetTester tester, {
  bool thumbnail = true,
}) async {
  final imageProvider = ResizeImage.resizeIfNeeded(
    thumbnail
        ? thumbnailCacheWidth(
            CharacterPortrait.profileWidth,
            tester.view.devicePixelRatio,
          )
        : null,
    null,
    CachedNetworkImageProvider(
      _portraitUrl,
      maxHeight: thumbnail ? coverImageMaxHeightDiskCache : null,
      maxWidth: thumbnail ? coverImageMaxWidthDiskCache : null,
    ),
  );
  final key = await imageProvider.obtainKey(ImageConfiguration.empty);
  final image = await tester.runAsync(
    () => createTestImage(width: 240, height: 400, cache: false),
  );

  imageCache.putIfAbsent(
    key,
    () => OneFrameImageStreamCompleter(
      SynchronousFuture(ImageInfo(image: image!)),
    ),
  );
  addTearDown(() => imageCache.evict(key));
}

void main() {
  const preview = VnCharacter(
    id: 'c1',
    name: 'Sample',
    original: 'Original name',
    vns: [VnCharacterVn(id: 'v1', role: 'main')],
  );

  void openCharacter(GlobalKey<NavigatorState> navigator) {
    navigator.currentState!.push<void>(
      MaterialPageRoute(
        builder: (_) => const CharacterScreen(
          association: VnVoiceActorAssociation(character: preview),
          vnId: 'v1',
        ),
      ),
    );
  }

  testWidgets('reopening a character reuses the loaded profile and sections', (
    tester,
  ) async {
    final adapter = RecordingHttpClientAdapter();
    final client = VndbClient(dio: Dio()..httpClientAdapter = adapter);
    final navigator = GlobalKey<NavigatorState>();

    addTearDown(client.close);
    adapter.enqueueJson({
      'results': [
        {
          'id': 'c1',
          'name': 'Sample',
          'description': 'Profile text',
          'vns': [
            {'id': 'v2', 'title': 'Sequel', 'spoiler': 1},
          ],
        },
      ],
    });
    adapter.enqueueJson({
      'results': [
        {
          'id': 'v1',
          'va': [
            {
              'character': {'id': 'c1', 'name': 'Sample'},
              'staff': {'id': 's1', 'name': 'Actor'},
            },
          ],
        },
      ],
    });
    adapter.enqueueJson({
      'results': [
        {'id': 'v2'},
      ],
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWithBuild(
            (_, _) => SettingsState(spoilerLevel: 1),
          ),
          publicVndbClientProvider.overrideWithValue(client),
        ],
        child: MaterialApp(
          navigatorKey: navigator,
          home: const SizedBox.shrink(),
        ),
      ),
    );

    openCharacter(navigator);
    await tester.pump();
    final loading = find.text('Loading character', skipOffstage: false);

    expect(loading, findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Profile text'), findsOneWidget);
    expect(find.text('Actor'), findsOneWidget);
    expect(find.text('Sequel'), findsOneWidget);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 1));
    openCharacter(navigator);
    await tester.pump();
    expect(loading, findsNothing);
    for (final text in ['Profile text', 'Actor', 'Sequel']) {
      expect(find.text(text, skipOffstage: false), findsOneWidget);
    }
    await tester.pumpAndSettle();
    expect(adapter.requests, hasLength(3));

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      navigator.currentContext!,
      listen: false,
    );
    final settings = container.read(settingsProvider.notifier);

    settings.state = settings.state.copyWith(spoilerLevel: 0);
    await tester.pumpAndSettle();
    openCharacter(navigator);
    await tester.pump();
    expect(find.text('Sequel', skipOffstage: false), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Sequel'), findsNothing);
    expect(find.text('Profile text'), findsOneWidget);
    expect(adapter.requests, hasLength(3));

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 15));
    await tester.pumpAndSettle();
    expect(container.read(vnCharacterProvider('c1').exists), isFalse);
    expect(container.read(novelCreditsProvider('v1').exists), isFalse);
    expect(
      container.read(visibleCharacterAppearancesProvider(('c1', 'v1')).exists),
      isFalse,
    );
  });

  testWidgets('a cached profile opens before credits and related novels load', (
    tester,
  ) async {
    final requests = <String>[];
    final navigator = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWithBuild((_, _) => SettingsState()),
          vnCharacterProvider.overrideWith((_, id) {
            requests.add(id);
            return preview.copyWith(description: 'Profile text');
          }),
          novelCreditsProvider.overrideWith((_, id) {
            requests.add(id);
            return const VnCredits();
          }),
          visibleCharacterAppearancesProvider.overrideWith((_, _) {
            requests.add('appearances');
            return [
              for (var i = 1; i <= 100; i++)
                VnCharacterVn(id: 'v${i + 1}', title: 'Novel $i'),
            ];
          }),
        ],
        child: MaterialApp(
          navigatorKey: navigator,
          home: const SizedBox.shrink(),
        ),
      ),
    );

    openCharacter(navigator);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Profile text'), findsOneWidget);
    expect(requests, ['c1']);

    await tester.pumpAndSettle();
    expect(requests, unorderedEquals(['c1', 'v1', 'appearances']));
    expect(find.text('Novel 1'), findsOneWidget);
    expect(find.text('Novel 100'), findsNothing);

    await tester.tap(find.text('Novel 1'));
    await tester.pumpAndSettle();
    expect(requests.last, 'v2');
    expect(find.text('Open visual novel'), findsOneWidget);

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Novel 100'), findsOneWidget);
    expect(find.text('Novel 1'), findsNothing);
    position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('Open visual novel'), findsOneWidget);
    expect(requests.where((request) => request == 'v1'), hasLength(1));
  });

  for (final dims in [
    null,
    const [240, 400],
  ]) {
    testWidgets('gallery shows the full portrait with dimensions $dims', (
      tester,
    ) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _cachePortrait(tester);
      await _cachePortrait(tester, thumbnail: false);

      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: CharacterProfilePortrait(
                character: preview.copyWith(
                  imageUrl: _portraitUrl,
                  imageDims: dims,
                ),
              ),
            ),
          ),
          for (final route
              in goRouter.configuration.routes.whereType<GoRoute>())
            if (route.path == '/gallery') route,
        ],
      );

      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsProvider.overrideWithBuild((_, _) => SettingsState()),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CharacterPortrait));
      await tester.pumpAndSettle();

      final portrait = find.descendant(
        of: find.byType(VnGalleryScreen),
        matching: find.byType(RawImage),
      );
      final image = tester.widget<RawImage>(portrait);
      final bounds = tester.getRect(portrait);
      final fitted = applyBoxFit(
        image.fit!,
        const Size(240, 400),
        bounds.size,
      );

      expect(fitted.source, const Size(240, 400));
      expect(fitted.destination, const Size(360, 600));
      if (dims != null) {
        expect(bounds.size, fitted.destination);
      }
    });
  }

  testWidgets(
    'the protected portrait stays in place through loading and retry',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.reset);
      await _cachePortrait(tester);

      final character = preview.copyWith(
        imageUrl: _portraitUrl,
        imageSexual: 1,
      );
      final first = Completer<VnCharacter>();
      var calls = 0;

      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            settingsProvider.overrideWithBuild((_, _) => SettingsState()),
            vnCharacterProvider.overrideWith((_, _) {
              calls++;

              if (calls == 1) {
                return first.future;
              }

              return character.copyWith(
                gender: ['f'],
                birthday: [9, 12],
                bloodType: 'o',
                height: 162,
                weight: 55,
                traits: [
                  const VnCharacterTrait(id: 'i1', name: 'Hidden', spoiler: 1),
                  const VnCharacterTrait(
                    id: 'i2',
                    name: 'Sensitive',
                    spoiler: 0,
                    sexual: true,
                  ),
                ],
              );
            }),
            visibleCharacterAppearancesProvider.overrideWith(
              (_, _) => const [],
            ),
            novelCreditsProvider.overrideWith((_, _) => const VnCredits()),
          ],
          child: MaterialApp(
            home: CharacterScreen(
              association: VnVoiceActorAssociation(character: character),
              vnId: 'v1',
            ),
          ),
        ),
      );

      final portrait = find.byType(CharacterPortrait);
      final bounds = tester.getRect(portrait);
      expect(
        bounds.right,
        lessThan(tester.getTopLeft(find.text('Original name')).dx),
      );
      expect(find.text('Main character'), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);
      expect(find.text('Loading character'), findsOneWidget);
      await tester.tap(portrait);
      expect(tester.takeException(), isNull);

      first.completeError(Exception('Offline'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load character.'), findsOneWidget);
      expect(tester.getRect(portrait), bounds);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(tester.getRect(portrait), bounds);
      expect(find.text('September 12'), findsOneWidget);
      expect(find.text('Traits'), findsNothing);
      expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);

      tester.view.physicalSize = const Size(320, 740);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('September 12')).dy,
        greaterThan(bounds.bottom),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
