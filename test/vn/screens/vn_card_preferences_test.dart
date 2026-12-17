import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/auth/providers/auth_provider.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_release.dart';
import 'package:visual_novel_observatory/vn/models/vn_ulist_entry.dart';
import 'package:visual_novel_observatory/vn/models/vndb_label.dart';
import 'package:visual_novel_observatory/vn/providers/vn_ulist_providers.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_detail_labels_sheet.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_detail_vote_sheet.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_release_tile.dart';
import 'package:visual_novel_observatory/vn/widgets/metadata_row.dart';
import 'package:visual_novel_observatory/vn/widgets/vn_card.dart';

import '../../helpers/test_harness.dart';

const _vn = VisualNovel(
  id: 'v1',
  title: 'Natsu',
  titles: [
    VnTitle(lang: 'ja', title: '夏', latin: 'Natsu', main: true),
    VnTitle(lang: 'en', title: 'Summer'),
  ],
);

void main() {
  testWidgets('a read-only account cannot edit from a card', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWithBuild((_, _) => SettingsState()),
          authProvider.overrideWithBuild(
            (_, _) => const AuthState(
              userId: 'u1',
              token: 'test',
              username: 'Reader',
            ),
          ),
        ],
        child: testMaterialApp(VnCard(vn: _vn, onTap: () {})),
      ),
    );
    await tester.longPress(find.text('Natsu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('list write access'), findsOneWidget);
    expect(find.text('My Vote'), findsNothing);
    expect(find.text('My Labels'), findsNothing);
  });

  testWidgets('a tap opens the novel and a long press offers both editors', (
    tester,
  ) async {
    var taps = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWithBuild(
            (_, _) => SettingsState(titleLanguage: 'en'),
          ),
          authProvider.overrideWithBuild(
            (_, _) => const AuthState(
              userId: 'u1',
              token: 'test',
              username: 'Reader',
              permissions: ['listwrite'],
            ),
          ),
          userUlistProvider.overrideWithBuild(
            (_, _) => const UserUlistState(
              entries: {
                'v1': VnUlistEntry(id: 'v1', vn: _vn, vote: 85, labels: [1]),
              },
            ),
          ),
          ulistLabelsProvider.overrideWithValue(const [
            VndbLabel(id: 1, label: 'Playing'),
          ]),
        ],
        child: testMaterialApp(VnCard(vn: _vn, onTap: () => taps++)),
      ),
    );
    final title = find.text('Summer');

    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(taps, 1);
    await tester.longPress(title);
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Labels'));
    await tester.pumpAndSettle();
    expect(find.byType(VnDetailLabelsSheet), findsOneWidget);
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.longPress(title);
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Vote'));
    await tester.pumpAndSettle();
    expect(find.byType(VnDetailVoteSheet), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 8.5);
    expect(taps, 1);
  });

  testWidgets('missing translation falls back to original or romanized title', (
    tester,
  ) async {
    for (final romanize in [true, false]) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(romanize),
          overrides: [
            settingsProvider.overrideWithBuild(
              (_, _) => SettingsState(
                titleLanguage: 'de',
                romanizeTitles: romanize,
              ),
            ),
          ],
          child: testMaterialApp(VnCard(vn: _vn, onTap: () {})),
        ),
      );

      expect(find.text(romanize ? 'Natsu' : '夏'), findsOneWidget);
    }
  });

  testWidgets('expanded editions include every language and platform', (
    tester,
  ) async {
    const release = VnRelease(
      id: 'r1',
      title: 'Summer edition',
      official: true,
      freeware: true,
      minage: 10,
      languages: [
        VnReleaseLanguage(lang: 'ja'),
        VnReleaseLanguage(lang: 'de'),
        VnReleaseLanguage(lang: 'en'),
      ],
      platforms: ['win', 'mac', 'lin'],
    );

    await tester.pumpWidget(
      testMaterialApp(const VnReleaseTile(vnId: 'v1', release: release)),
    );
    await tester.tap(find.textContaining('more'));
    await tester.pumpAndSettle();

    for (final label in ['EN', 'JA', 'DE', 'Windows', 'Mac OS', 'Linux']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('playtime keeps minutes and falls back when missing', (
    tester,
  ) async {
    for (final (minutes, expected) in [
      (45, '45 min'),
      (60, '1 hr'),
      (90, '1h 30m'),
      (120, '2 hrs'),
      (null, '< 2 hrs'),
    ]) {
      await tester.pumpWidget(
        testMaterialApp(
          MetadataRow(vn: _vn.copyWith(lengthMinutes: minutes, length: 1)),
        ),
      );
      expect(find.text(expected), findsOneWidget);
    }
  });
}
