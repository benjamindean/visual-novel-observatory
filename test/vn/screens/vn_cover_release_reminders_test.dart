import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/settings/providers/settings_provider.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_release.dart';
import 'package:visual_novel_observatory/vn/providers/vn_release_reminder_provider.dart';
import 'package:visual_novel_observatory/vn/providers/vn_releases_providers.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_detail_cover_sliver.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('cover bell is opposite Back and shows full edition names', (
    tester,
  ) async {
    const title = 'Northern Lights – The Winter Chronicle';
    const regular = '$title – Regular Edition';
    const limited = '$title – Limited Edition';

    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            () => TestSettingsNotifier(SettingsState()),
          ),
          vnUpcomingReleasesProvider.overrideWith(
            (ref, id) async => const [
              VnRelease(id: 'r1', title: regular, released: '2099-01-02'),
              VnRelease(id: 'r2', title: limited, released: '2099-01-02'),
            ],
          ),
          releaseReminderProvider.overrideWith2(UnscheduledReminder.new),
        ],
        child: testMaterialApp(
          const CustomScrollView(
            slivers: [
              VnDetailCoverSliver(
                vn: VisualNovel(id: 'v17', title: 'Novel'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bell = find.byTooltip('Release reminders');
    final back = find.byIcon(Icons.arrow_back_ios_new_rounded);

    expect(tester.getCenter(bell).dy, tester.getCenter(back).dy);
    expect(tester.getCenter(bell).dx, greaterThan(tester.getCenter(back).dx));

    await tester.tap(bell);
    await tester.pumpAndSettle();

    expect(find.text('Release reminders'), findsOneWidget);
    for (final edition in [regular, limited]) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(edition),
      );

      expect(paragraph.didExceedMaxLines, isFalse);
    }
    expect(
      find.byTooltip('Remind me on release day').hitTestable(),
      findsNWidgets(2),
    );
  });
}

class UnscheduledReminder extends ReleaseReminderNotifier {
  UnscheduledReminder(super.releaseId);

  @override
  Future<bool> build() async => false;
}
