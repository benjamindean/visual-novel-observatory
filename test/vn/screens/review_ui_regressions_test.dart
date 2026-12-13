import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_tag.dart';
import 'package:visual_novel_observatory/vn/models/vn_ulist_entry.dart';
import 'package:visual_novel_observatory/vn/models/vndb_label.dart';
import 'package:visual_novel_observatory/vn/providers/vn_tags_providers.dart';
import 'package:visual_novel_observatory/vn/providers/vn_ulist_providers.dart';
import 'package:visual_novel_observatory/vn/screens/filter/filter_release_date_button.dart';
import 'package:visual_novel_observatory/vn/screens/filter/filter_tags_tile.dart';
import 'package:visual_novel_observatory/vn/screens/tag_filter/tag_filter_screen.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_detail_labels_sheet.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('tag summaries follow changes to content visibility', (
    tester,
  ) async {
    final container = ProviderContainer.test(
      overrides: [
        settingsProvider.overrideWith(
          () => TestSettingsNotifier(SettingsState(blurSexualContent: false)),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: testMaterialApp(
          FilterTagsTile(
            selectedTags: const [
              VnTag(id: 'g1', name: 'Visible tag', category: 'cont'),
              VnTag(id: 'g2', name: 'Hidden tag', category: 'ero'),
            ],
            onTagsChanged: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Hidden tag'), findsOneWidget);

    container.read(settingsProvider.notifier).state = SettingsState();
    await tester.pump();
    expect(find.text('Visible tag'), findsOneWidget);
    expect(find.text('Hidden tag'), findsNothing);
  });

  testWidgets('failed tag loading offers a retry and shows recovered tags', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
          localTagsProvider.overrideWith(RetryTagsNotifier.new),
        ],
        child: const MaterialApp(home: TagFilterScreen(initialTags: [])),
      ),
    );
    expect(find.text('Could not load tags.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Recovered tag'), findsOneWidget);
    expect(find.text('Could not load tags.'), findsNothing);
  });

  testWidgets('release date buttons grow for large text', (tester) async {
    await tester.pumpWidget(
      testMaterialApp(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Center(
            child: SizedBox(
              width: 220,
              child: FilterReleaseDateButton(
                label: 'From',
                value: '2026-01-01',
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(FilterReleaseDateButton)).height,
      greaterThan(64),
    );
  });

  testWidgets('labels cannot be changed while the user entry is loading', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ulistLabelsProvider.overrideWith(
            (ref) => const [VndbLabel(id: 1, label: 'Playing')],
          ),
          vnUlistProvider.overrideWith(
            (ref, id) => const VnUlistState(isLoading: true),
          ),
        ],
        child: testMaterialApp(
          const VnDetailLabelsSheet(
            vn: VisualNovel(id: 'v1', title: 'Novel'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Playing'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isFalse,
    );
  });

  testWidgets('Save compares label membership and ignores selection order', (
    tester,
  ) async {
    final notifier = RecordingLabelsNotifier();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userUlistProvider.overrideWith(() => notifier),
          ulistLabelsProvider.overrideWith(
            (ref) => const [
              VndbLabel(id: 1, label: 'Playing'),
              VndbLabel(id: 2, label: 'Finished'),
            ],
          ),
        ],
        child: testMaterialApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showVnLabelsSheet(
                context,
                const VisualNovel(id: 'v1', title: 'Novel'),
              ),
              child: const Text('Open labels'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open labels'));
    await tester.pumpAndSettle();
    final save = find.widgetWithText(ElevatedButton, 'Save');

    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    await tester.tap(find.text('Playing'));
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(save).onPressed, isNotNull);
    await tester.tap(find.text('Playing'));
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    await tester.tap(find.text('Finished'));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(notifier.writes, [
      unorderedEquals([1, 7]),
    ]);
    expect(find.byType(VnDetailLabelsSheet), findsNothing);
  });

  testWidgets(
    'My Labels keeps a fixed gap above Save for any bottom inset',
    (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ulistLabelsProvider.overrideWith(
              (ref) => const [VndbLabel(id: 1, label: 'Playing')],
            ),
            vnUlistProvider.overrideWith((ref, id) => const VnUlistState()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showVnLabelsSheet(
                    context,
                    const VisualNovel(id: 'v1', title: 'Novel'),
                  ),
                  child: const Text('Open labels'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open labels'));

      for (final inset in [0.0, 34.0]) {
        tester.view.viewPadding = FakeViewPadding(bottom: inset);
        tester.view.padding = FakeViewPadding(bottom: inset);
        await tester.pumpAndSettle();
        final label = tester.getRect(find.byType(CheckboxListTile));
        final save = tester.getRect(find.byType(ElevatedButton));

        expect(save.top - label.bottom, 16);
        expect(844 - save.bottom, inset + 24);
      }

      await tester.tap(find.text('Playing'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(VnDetailLabelsSheet), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}

class RecordingLabelsNotifier extends UserUlistNotifier {
  final writes = <List<int>>[];

  @override
  Future<UserUlistState> build() async => const UserUlistState(
    entries: {
      'v1': VnUlistEntry(id: 'v1', labels: [1, 2, 7]),
    },
  );

  @override
  Future<bool> updateLabels(
    String vnId,
    List<int> labels, {
    VisualNovel? vn,
  }) async {
    writes.add(labels);

    return true;
  }
}

class RetryTagsNotifier extends LocalTagsNotifier {
  @override
  LocalTagsState build() => const LocalTagsState(
    errorMessage: 'Could not load tags.',
  );

  @override
  Future<void> fetchAndCacheAllTags() async {
    state = const LocalTagsState(
      tags: [VnTag(id: 'g1', name: 'Recovered tag', category: 'cont')],
    );
  }
}
