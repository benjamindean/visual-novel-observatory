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

  testWidgets('tag searches follow visibility changes and trim whitespace', (
    tester,
  ) async {
    final container = ProviderContainer.test(
      overrides: [
        settingsProvider.overrideWith(
          () => TestSettingsNotifier(SettingsState()),
        ),
        localTagsProvider.overrideWithBuild(
          (_, _) => const LocalTagsState(
            tags: [
              VnTag(id: 'g1', name: 'Shared visible', category: 'cont'),
              VnTag(id: 'g2', name: 'Shared hidden', category: 'ero'),
              VnTag(id: 'g3', name: 'Other', category: 'cont'),
            ],
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: TagFilterScreen(initialTags: [])),
      ),
    );
    await tester.enterText(find.byType(TextField), '  SHARED  ');
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Shared visible'), findsOneWidget);
    expect(find.text('Shared hidden'), findsNothing);
    expect(find.text('Other'), findsNothing);

    container.read(settingsProvider.notifier).state = SettingsState(
      blurSexualContent: false,
    );
    await tester.pump();
    expect(find.text('Shared hidden'), findsOneWidget);
    expect(find.text('Other'), findsNothing);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(find.text('Other'), findsOneWidget);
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
    expect(find.text('Save Tags'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Recovered tag'), findsOneWidget);
    expect(find.text('Save Tags'), findsOneWidget);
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

  Future<void> openLabels(
    WidgetTester tester,
    RecordingLabelsNotifier notifier,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userUlistProvider.overrideWith(() => notifier),
          ulistLabelsProvider.overrideWith(
            (ref) => const [
              VndbLabel(id: 1, label: 'Playing'),
              VndbLabel(id: 2, label: 'Finished'),
              VndbLabel(id: 3, label: 'Stalled'),
              VndbLabel(id: 4, label: 'Dropped'),
              VndbLabel(id: 5, label: 'Wishlist'),
              VndbLabel(id: 10, label: 'Favorites'),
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
  }

  testWidgets('changing status keeps unrelated labels and allows undo', (
    tester,
  ) async {
    final notifier = RecordingLabelsNotifier([1, 5, 10]);
    final save = find.widgetWithText(ElevatedButton, 'Save');
    bool checked(String text) => tester
        .widget<CheckboxListTile>(
          find.widgetWithText(CheckboxListTile, text),
        )
        .value!;

    await openLabels(tester, notifier);
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    const statuses = ['Playing', 'Finished', 'Stalled', 'Dropped'];

    for (final status in statuses.skip(1)) {
      await tester.tap(find.text(status));
      await tester.pumpAndSettle();
      expect(statuses.where(checked), [status]);
      expect(checked('Wishlist'), isTrue);
      expect(checked('Favorites'), isTrue);
    }

    expect(tester.widget<ElevatedButton>(save).onPressed, isNotNull);
    await tester.tap(find.text('Playing'));
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    await tester.tap(find.text('Playing'));
    await tester.pumpAndSettle();
    expect(statuses.where(checked), isEmpty);
    await tester.tap(find.text('Finished'));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(notifier.writes, [
      unorderedEquals([2, 5, 10]),
    ]);
    expect(find.byType(VnDetailLabelsSheet), findsNothing);
  });

  testWidgets('a sync during editing preserves both sets of label changes', (
    tester,
  ) async {
    final notifier = RecordingLabelsNotifier([1]);

    await openLabels(tester, notifier);
    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    notifier.refreshLabels([2, 10]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(notifier.writes, [
      unorderedEquals([2, 5, 10]),
    ]);
  });

  testWidgets('conflicting saved statuses require an explicit choice', (
    tester,
  ) async {
    final notifier = RecordingLabelsNotifier([1, 2, 10]);
    final save = find.widgetWithText(ElevatedButton, 'Save');

    await openLabels(tester, notifier);
    expect(find.textContaining('Choose one reading status'), findsOneWidget);
    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    await tester.tap(find.text('Finished'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Choose one reading status'), findsNothing);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(notifier.writes, [
      unorderedEquals([2, 5, 10]),
    ]);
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
  RecordingLabelsNotifier(this.initialLabels);

  final List<int> initialLabels;
  final writes = <List<int>>[];

  void refreshLabels(List<int> labels) {
    state = AsyncData(
      UserUlistState(
        entries: {
          'v1': VnUlistEntry(id: 'v1', labels: labels),
        },
      ),
    );
  }

  @override
  Future<UserUlistState> build() async => UserUlistState(
    entries: {
      'v1': VnUlistEntry(id: 'v1', labels: initialLabels),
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
