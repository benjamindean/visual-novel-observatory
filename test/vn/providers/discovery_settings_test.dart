import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visual_novel_observatory/core/api/vndb_client.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/vndb_catalog.dart';
import 'package:visual_novel_observatory/vn/providers/vn_core_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vndb_discovery_providers.dart';

import '../../core/api/vndb_client_test.dart' show RecordingHttpClientAdapter;
import '../../helpers/test_harness.dart';

void main() {
  for (final leaveEarly in [false, true]) {
    final timing = leaveEarly ? 'after' : 'before';

    test(
      'reopening a profile retries a request that failed $timing leaving',
      () async {
        final adapter = RecordingHttpClientAdapter();
        final client = VndbClient(dio: Dio()..httpClientAdapter = adapter);
        final container = ProviderContainer.test(
          retry: (_, _) => null,
          overrides: [
            publicVndbClientProvider.overrideWithValue(client),
            settingsProvider.overrideWithBuild((_, _) => SettingsState()),
          ],
        );
        final profile = catalogProfileProvider((
          kind: CatalogKind.staff,
          id: 's1',
        ));

        addTearDown(client.close);
        adapter.failConnection = true;
        final first = container.listen(profile, (_, _) {});
        final failure = expectLater(
          container.read(profile.future),
          throwsA(isA<DioException>()),
        );

        if (leaveEarly) {
          first.close();
        }

        await failure;

        if (!leaveEarly) {
          expect(container.read(profile).hasError, isTrue);
          first.close();
        }

        await container.pump();

        adapter.failConnection = false;
        adapter.enqueueJson({
          'results': [
            {'id': 's1', 'name': 'Sample actor'},
          ],
        });
        final second = container.listen(profile, (_, _) {});

        expect(container.read(profile).isLoading, isTrue);
        expect((await container.read(profile.future))?.name, 'Sample actor');
        second.close();
        await container.pump();

        expect(container.read(profile).asData?.value?.name, 'Sample actor');
        expect(adapter.requests, hasLength(2));
      },
    );
  }

  test('character results retain portrait sensitivity in recents', () async {
    final adapter = RecordingHttpClientAdapter();
    final client = VndbClient(dio: Dio()..httpClientAdapter = adapter);
    final container = ProviderContainer.test(
      overrides: [
        publicVndbClientProvider.overrideWithValue(client),
        settingsProvider.overrideWith(
          () => TestSettingsNotifier(
            SettingsState(disableExplicitContent: false),
          ),
        ),
      ],
    );
    final directory = catalogDirectoryProvider((
      kind: CatalogKind.character,
      query: 'Sample',
      traitId: null,
      staffId: null,
      page: 1,
    ));

    addTearDown(client.close);
    adapter.enqueueJson({
      'results': [
        for (final id in ['c1', 'c2'])
          {
            'id': id,
            'name': 'Sample',
            'vns': [
              {'id': 'v1', 'spoiler': 0},
            ],
            'image': {
              'url': 'https://example.org/$id',
              'sexual': 1.5,
              'violence': 0.7,
            },
          },
      ],
      'more': false,
    });
    final page = await container.read(directory.future);
    final saved = CatalogEntry.fromJson(
      jsonDecode(jsonEncode(page.entries.last)),
    );

    expect(page.entries.first.imageUrl, 'https://example.org/c1');
    expect(saved.imageUrl, 'https://example.org/c2');
    expect(saved.imageSexual, 1.5);
    expect(saved.imageViolence, 0.7);
    expect(adapter.requests, hasLength(1));
  });

  test(
    'catalog requests reload only when their query settings change',
    () async {
      final adapter = RecordingHttpClientAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      final client = VndbClient(dio: dio);
      addTearDown(client.close);
      final container = ProviderContainer.test(
        overrides: [
          publicVndbClientProvider.overrideWithValue(client),
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(
              SettingsState(
                disableExplicitContent: false,
                blurSexualContent: false,
              ),
            ),
          ),
        ],
      );
      final directories = [
        for (final kind in [
          CatalogKind.staff,
          CatalogKind.character,
          CatalogKind.tag,
        ])
          catalogDirectoryProvider((
            kind: kind,
            query: '',
            traitId: null,
            staffId: null,
            page: 1,
          )),
      ];
      final profile = catalogProfileProvider((
        kind: CatalogKind.staff,
        id: 's1',
      ));

      for (final provider in directories) {
        adapter.enqueueJson({'results': [], 'more': false});
        container.listen(provider, (_, _) {});
        await container.read(provider.future);
      }
      adapter.enqueueJson({'results': [], 'more': false});
      container.listen(profile, (_, _) {});
      await container.read(profile.future);
      expect(adapter.requests.length, 4);

      adapter.enqueueJson({'results': [], 'more': false});
      final settings = container.read(settingsProvider.notifier);

      settings.state = settings.state.copyWith(blurSexualContent: true);
      await container.pump();
      await container.read(directories.last.future);
      expect(adapter.requests.length, 5);
      expect(adapter.requests.last.path, '/tag');

      adapter.enqueueJson({'results': [], 'more': false});
      settings.state = settings.state.copyWith(spoilerLevel: 1);
      await container.pump();
      await container.read(directories[1].future);
      expect(adapter.requests.length, 6);
      expect(adapter.requests.last.path, '/character');

      settings.state = settings.state.copyWith(themeMode: 'dark');
      await container.pump();
      expect(adapter.requests.length, 6);
    },
  );
}
