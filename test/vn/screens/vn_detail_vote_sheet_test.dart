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
  testWidgets('current rating is centered above the selected score', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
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
    final heading = tester.getRect(find.text('My Vote'));
    final current = tester.getRect(find.text('Current: 8.5'));
    final score = tester.getRect(find.text('8.5 / 10'));

    expect(heading.center.dy, tester.getCenter(find.byTooltip('Close')).dy);
    expect(current.center.dx, 195);
    expect(current.center.dx, score.center.dx);
    expect(current.bottom, lessThanOrEqualTo(score.top));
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

  testWidgets('only a changed fractional vote enables Save Vote', (
    tester,
  ) async {
    final notifier = await openVoteSheet(tester, vote: 85);
    final save = find.widgetWithText(ElevatedButton, 'Save Vote');
    final slider = find.byType(Slider);

    expect(find.text('8.5 / 10'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    await tester.tap(slider);
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(save).onPressed, isNotNull);
    expect(find.text('Current: 8.5'), findsOneWidget);
    tester.widget<Slider>(slider).onChanged!(8.5);
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    expect(notifier.writes, isEmpty);

    tester.widget<Slider>(slider).onChanged!(9.3);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Vote'));
    await tester.pumpAndSettle();

    expect(find.text('Save Vote'), findsNothing);
    expect(notifier.writes, [93]);
  });

  testWidgets('an unrated novel needs a selection and Close discards edits', (
    tester,
  ) async {
    final notifier = await openVoteSheet(tester);
    final save = find.widgetWithText(ElevatedButton, 'Save Vote');

    expect(find.text('8.0 / 10'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    await tester.tap(find.byType(Slider));
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(save).onPressed, isNotNull);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(VnDetailVoteSheet), findsNothing);
    expect(notifier.writes, isEmpty);
  });

  testWidgets('tapping the default score saves 8.0 on an unrated novel', (
    tester,
  ) async {
    final notifier = await openVoteSheet(tester);
    final save = find.widgetWithText(ElevatedButton, 'Save Vote');
    final slider = find.byType(Slider);
    final bounds = tester.getRect(slider);
    // The Material slider reserves 24 pixels at each end of its track.
    final track = bounds.deflate(24);
    final thumb = track.centerLeft + Offset(track.width * 7 / 9, 0);

    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    await tester.tapAt(thumb);
    await tester.pumpAndSettle();
    expect(find.text('8.0 / 10'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(save).onPressed, isNotNull);
    expect(notifier.writes, isEmpty);

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(notifier.writes, [80]);
    expect(find.byType(VnDetailVoteSheet), findsNothing);
  });

  testWidgets('an unchanged rating can still be cleared', (tester) async {
    final notifier = await openVoteSheet(tester, vote: 85);

    await tester.tap(find.text('Clear Vote'));
    await tester.pumpAndSettle();
    expect(notifier.writes, [null]);
    expect(find.byType(VnDetailVoteSheet), findsNothing);
  });
}

Future<RecordingVoteNotifier> openVoteSheet(
  WidgetTester tester, {
  int? vote,
}) async {
  final notifier = RecordingVoteNotifier(vote: vote);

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

  return notifier;
}

class RecordingVoteNotifier extends UserUlistNotifier {
  RecordingVoteNotifier({this.vote = 85});

  final int? vote;
  final writes = <int?>[];

  @override
  Future<UserUlistState> build() async => UserUlistState(
    entries: {
      'v17': VnUlistEntry(id: 'v17', vn: _vn, vote: vote),
    },
  );

  @override
  Future<bool> updateVote(VisualNovel vn, int? voteScore) async {
    writes.add(voteScore);

    return true;
  }
}
