import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_tag.dart';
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
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isFalse,
    );
  });

  testWidgets('label sheet retains main spacing around the Save button', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ulistLabelsProvider.overrideWith(
            (ref) => const [VndbLabel(id: 1, label: 'Playing')],
          ),
          vnUlistProvider.overrideWith((ref, id) => const VnUlistState()),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(bottom: 34),
            ),
            child: child!,
          ),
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
    await tester.pumpAndSettle();
    final label = tester.getRect(find.byType(CheckboxListTile));
    final save = tester.getRect(find.byType(ElevatedButton));

    expect(save.top - label.bottom, 34);
    expect(844 - save.bottom, 34 + 24);
    expect(tester.takeException(), isNull);
  });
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
