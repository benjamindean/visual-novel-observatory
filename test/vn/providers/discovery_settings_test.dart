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
