import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/vn/models/visual_novel.dart';
import 'package:visual_novel_observatory/vn/models/vn_ulist_entry.dart';
import 'package:visual_novel_observatory/vn/providers/vn_ulist_providers.dart';
import 'package:visual_novel_observatory/vn/screens/vn_detail/widgets/vn_detail_vote_sheet.dart';

import '../../helpers/test_harness.dart';

const _vn = VisualNovel(id: 'v17', title: 'Ever17');

void main() {
  testWidgets('vote heading uses the available width before wrapping', (
    tester,
  ) async {
    // Ahem's wide glyphs need more width than the app's proportional font.
    await tester.binding.setSurfaceSize(const Size(700, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userUlistProvider.overrideWith(RecordingVoteNotifier.new),
        ],
        child: testMaterialApp(const VnDetailVoteSheet(vn: _vn)),
      ),
    );
    await tester.pumpAndSettle();
    final heading = tester.getRect(find.text('Rate Visual Novel'));
    final current = tester.getRect(find.text('Current: 8.5'));

    expect(heading.center.dy, current.center.dy);
    expect(heading.height, lessThan(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('vote sheet fits a narrow screen with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userUlistProvider.overrideWith(RecordingVoteNotifier.new),
        ],
        child: testMaterialApp(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: VnDetailVoteSheet(vn: _vn),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Current: 8.5'), findsOneWidget);
  });

  testWidgets('saving an unchanged fractional vote makes no write', (
    tester,
  ) async {
    final notifier = RecordingVoteNotifier();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [userUlistProvider.overrideWith(() => notifier)],
        child: testMaterialApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showVnVoteSheet(context, _vn),
              child: const Text('Open vote'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open vote'));
    await tester.pumpAndSettle();

    expect(find.text('8.5 / 10'), findsOneWidget);

    await tester.tap(find.text('Save Vote'));
    await tester.pumpAndSettle();

    expect(find.text('Save Vote'), findsNothing);
    expect(notifier.writes, isEmpty);
  });
}

class RecordingVoteNotifier extends UserUlistNotifier {
  final writes = <int?>[];

  @override
  Future<UserUlistState> build() async => const UserUlistState(
    entries: {
      'v17': VnUlistEntry(id: 'v17', vn: _vn, vote: 85),
    },
  );

  @override
  Future<bool> updateVote(VisualNovel vn, int? voteScore) async {
    writes.add(voteScore);

    return true;
  }
}
