import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visual_novel_observatory/core/widgets/app_empty_state.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/theme/app_theme.dart';
import 'package:visual_novel_observatory/vn/constants/vndb_languages.dart';
import 'package:visual_novel_observatory/vn/constants/vndb_platforms.dart';
import 'package:visual_novel_observatory/vn/models/vn_tag.dart';
import 'package:visual_novel_observatory/vn/providers/vn_tags_providers.dart';
import 'package:visual_novel_observatory/vn/screens/filter/filter_tags_tile.dart';
import 'package:visual_novel_observatory/vn/screens/home/home_create_filter_screen.dart';
import 'package:visual_novel_observatory/vn/screens/home/widgets/home_filter_name_field.dart';
import 'package:visual_novel_observatory/vn/screens/language_filter/language_filter_screen.dart';
import 'package:visual_novel_observatory/vn/screens/platform_filter/platform_filter_screen.dart';
import 'package:visual_novel_observatory/vn/screens/tag_filter/tag_filter_screen.dart';
import 'package:visual_novel_observatory/vn/screens/vn_by_tag/widgets/tag_home_filter_button.dart';
import 'package:visual_novel_observatory/vn/widgets/bottom_action_bar.dart';
import 'package:visual_novel_observatory/vn/widgets/filter_selectable_list_tile.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('tag action pre-fills the name and tag in a new tab', (
    tester,
  ) async {
    const tag = VnTag(
      id: 'g13',
      name: 'A Tag With a Name Longer Than Thirty Characters',
      category: 'cont',
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: TagHomeFilterButton(tag: tag),
          ),
        ),
        GoRoute(
          path: '/home/create-filter',
          builder: (_, state) => HomeCreateFilterScreen(
            initialTag: state.extra as VnTag?,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    final create = find.widgetWithText(FilledButton, 'Create Home Tab');
    final button = find
        .descendant(of: create, matching: find.byType(Material))
        .first;

    expect(tester.getSize(button).height, lessThan(kMinInteractiveDimension));
    expect(
      tester.getSize(create).height,
      greaterThanOrEqualTo(kMinInteractiveDimension),
    );
    await tester.tap(create);
    await tester.pumpAndSettle();

    final name = tester.widget<HomeFilterNameField>(
      find.byType(HomeFilterNameField),
    );
    final tags = tester.widget<FilterTagsTile>(
      find.byType(FilterTagsTile).first,
    );

    expect(find.text('New Tab'), findsOneWidget);
    expect(name.controller.text, tag.name);
    expect(name.maxLength, tag.name.length);
    expect(tags.selectedTags, [tag]);
    final subtitle = find.text(
      'Match release language, platform and type together.',
    );
    final style = tester.widget<Text>(subtitle).style!;

    expect(style.fontSize, 12);
    expect(style.color, tester.element(subtitle).appTextMuted);
  });

  final tags = [
    for (var i = 1; i <= 30; i++) VnTag(id: 'g$i', name: 'Tag $i'),
  ];

  for (final (picker, lastLabel) in [
    (
      const LanguageFilterScreen(initialLanguageIds: []),
      vndbLanguages.last.label,
    ),
    (
      const PlatformFilterScreen(initialPlatformIds: []),
      vndbPlatforms.last.label,
    ),
    (const TagFilterScreen(initialTags: []), tags.last.name),
  ]) {
    testWidgets(
      '${picker.runtimeType} floats over results and clears the last row',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsProvider.overrideWith(
                () => TestSettingsNotifier(SettingsState()),
              ),
              localTagsProvider.overrideWithBuild(
                (_, _) => LocalTagsState(tags: tags),
              ),
            ],
            child: MaterialApp(
              home: MediaQuery.withClampedTextScaling(
                minScaleFactor: 2,
                child: picker,
              ),
            ),
          ),
        );

        final input = find.byType(TextField);
        final list = find.byType(ListView);
        final barTop = tester.getTopLeft(find.byType(BottomActionBar)).dy;

        expect(tester.getBottomLeft(list).dy, barTop);
        expect(tester.getBottomLeft(input).dy, barTop - 8);
        await tester.tap(input);
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await tester.pumpAndSettle();

        final field = tester.getRect(input);

        expect(field.bottom, 340 - 8);
        expect(tester.getBottomLeft(list).dy, 340);
        await tester.scrollUntilVisible(
          find.text(lastLabel),
          250,
          scrollable: find.descendant(
            of: list,
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();

        final lastRow = find.widgetWithText(ListTile, lastLabel);

        expect(tester.getRect(input), field);
        expect(tester.getBottomLeft(lastRow).dy, lessThan(field.top));
        expect(lastRow.hitTestable(), findsOneWidget);
        await tester.enterText(input, 'no matching result');
        await tester.pumpAndSettle();
        expect(find.textContaining('found matching'), findsOneWidget);
        expect(
          tester.getBottomLeft(find.byType(AppEmptyState)).dy,
          lessThan(field.top),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('language selector searches, selects, and returns language IDs', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: _LanguageSelectorHost()));

    await tester.tap(find.text('Open languages'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Japanese');
    await tester.pump();

    final japaneseTile = find.widgetWithText(
      FilterSelectableListTile,
      'Japanese',
    );

    expect(japaneseTile, findsOneWidget);
    expect(find.text('English'), findsNothing);
    await tester.tap(japaneseTile);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Save Languages'));
    await tester.pumpAndSettle();
    expect(find.text('Languages: ja'), findsOneWidget);
  });

  testWidgets(
    'language selector puts initial selections first and clears them',
    (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LanguageFilterScreen(initialLanguageIds: ['en']),
        ),
      );

      final englishTop = tester.getTopLeft(find.text('English')).dy;
      final arabicTop = tester.getTopLeft(find.text('Arabic')).dy;

      expect(englishTop, lessThan(arabicTop));
      expect(find.text('1'), findsOneWidget);
      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(find.text('1'), findsNothing);
    },
  );

  testWidgets('platform selector searches, selects, and returns platform IDs', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: _PlatformSelectorHost()));

    await tester.tap(find.text('Open platforms'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Android');
    await tester.pump();

    final androidTile = find.widgetWithText(
      FilterSelectableListTile,
      'Android',
    );

    expect(androidTile, findsOneWidget);
    expect(find.text('Windows'), findsNothing);
    await tester.tap(androidTile);
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Save Platforms'));
    await tester.pumpAndSettle();
    expect(find.text('Platforms: and'), findsOneWidget);
  });
}

class _LanguageSelectorHost extends StatefulWidget {
  const _LanguageSelectorHost();

  @override
  State<_LanguageSelectorHost> createState() => _LanguageSelectorHostState();
}

class _LanguageSelectorHostState extends State<_LanguageSelectorHost> {
  List<String>? _selection;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Languages: ${_selection?.join(',') ?? 'none'}'),
            ElevatedButton(
              onPressed: () async {
                final selection = await Navigator.of(context)
                    .push<List<String>>(
                      MaterialPageRoute(
                        builder: (context) => const LanguageFilterScreen(
                          initialLanguageIds: [],
                        ),
                      ),
                    );

                if (selection != null && mounted) {
                  setState(() {
                    _selection = selection;
                  });
                }
              },
              child: const Text('Open languages'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlatformSelectorHost extends StatefulWidget {
  const _PlatformSelectorHost();

  @override
  State<_PlatformSelectorHost> createState() => _PlatformSelectorHostState();
}

class _PlatformSelectorHostState extends State<_PlatformSelectorHost> {
  List<String>? _selection;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Platforms: ${_selection?.join(',') ?? 'none'}'),
            ElevatedButton(
              onPressed: () async {
                final selection = await Navigator.of(context)
                    .push<List<String>>(
                      MaterialPageRoute(
                        builder: (context) => const PlatformFilterScreen(
                          initialPlatformIds: [],
                        ),
                      ),
                    );

                if (selection != null && mounted) {
                  setState(() {
                    _selection = selection;
                  });
                }
              },
              child: const Text('Open platforms'),
            ),
          ],
        ),
      ),
    );
  }
}
