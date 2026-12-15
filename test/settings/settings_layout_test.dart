import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/auth/providers/auth_provider.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/settings/screens/settings/spoiler_tile.dart';
import 'package:visual_novel_observatory/settings/screens/settings/theme_mode_tile.dart';
import 'package:visual_novel_observatory/settings/screens/settings/theme_tile.dart';
import 'package:visual_novel_observatory/settings/screens/settings/vndb_profile_card.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/providers/vn_ulist_providers.dart';
import 'package:visual_novel_observatory/vn/widgets/metadata_row.dart';

import '../helpers/test_harness.dart';

void main() {
  testWidgets('large text stacks settings, profile actions and novel details', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(
              SettingsState(themeName: 'material', spoilerLevel: 1),
            ),
          ),
          authProvider.overrideWithBuild(
            (_, _) => const AuthState(username: 'Reader', userId: 'u1'),
          ),
          userUlistProvider.overrideWithBuild((_, _) => const UserUlistState()),
        ],
        child: MaterialApp(
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            child: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    ThemeModeTile(),
                    ThemeTile(),
                    SpoilerTile(),
                    VndbProfileCard(),
                    MetadataRow(
                      vn: VisualNovel(
                        id: 'v1',
                        title: 'Sample',
                        released: '2004-04-28',
                        lengthMinutes: 4692,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    void expectAbove(String first, String second) {
      expect(
        tester.getBottomLeft(find.text(first)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.text(second)).dy),
      );
    }

    expectAbove('Theme Mode', 'Follow System');
    expectAbove('App Theme', 'Material Default');
    expectAbove('Spoiler Filter', 'Show Minor Spoilers');
    expectAbove('Sync Data', 'Disconnect');
    expectAbove('28 Apr 2004', '78h 12m');
    await tester.tap(find.text('Material Default'));
    await tester.pumpAndSettle();
    expect(find.text('Material Default'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
