import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/providers/auth_provider.dart';
import '../../core/widgets/app_bottom_sheet.dart';
import '../../core/widgets/app_sheet_header.dart';
import '../../core/widgets/content_bottom_padding.dart';
import '../models/visual_novel.dart';
import '../providers/title_preference_provider.dart';
import '../providers/vn_ulist_providers.dart';
import '../screens/vn_detail/widgets/vn_detail_labels_sheet.dart';
import '../screens/vn_detail/widgets/vn_detail_vote_sheet.dart';
import 'connect_vndb_button.dart';

enum _Action { labels, vote }

class VnCardActions extends ConsumerWidget {
  const VnCardActions({super.key, required this.vn});

  final VisualNovel vn;

  static Future<void> show(BuildContext context, VisualNovel vn) async {
    final selection = await showAppBottomSheet<(_Action, VisualNovel)>(
      context,
      builder: (_) => VnCardActions(vn: vn),
    );

    if (!context.mounted || selection == null) {
      return;
    }

    final (action, selected) = selection;

    switch (action) {
      case _Action.labels:
        await showVnLabelsSheet(context, selected);
      case _Action.vote:
        await showVnVoteSheet(context, selected);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final account = auth.value;
    final list = account?.canWriteList == true
        ? ref.watch(vnUlistProvider(vn.id))
        : null;
    final vote = list?.entry?.vote;
    // Related-work cards may carry only a partial VN. Keep the saved metadata.
    final selected = list?.entry?.vn ?? vn;

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: contentBottomPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(
            title: ref.watch(titlePreferenceProvider).forNovel(vn),
          ),
          if (auth.isLoading || list?.isLoading == true)
            const Center(child: CircularProgressIndicator())
          else if (account == null || !account.isAuthenticated)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: ConnectVndbButton(),
            )
          else if (!account.canWriteList)
            const ListTile(
              title: Text(
                'Your VNDB token needs list write access to edit labels or vote.',
              ),
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.label_outline_rounded),
              title: const Text('My Labels'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pop(context, (_Action.labels, selected)),
            ),
            ListTile(
              leading: const Icon(Icons.star_outline_rounded),
              title: const Text('My Vote'),
              trailing: vote == null
                  ? const Icon(Icons.chevron_right_rounded)
                  : Text('${(vote / 10).toStringAsFixed(1)} / 10'),
              onTap: () => Navigator.pop(context, (_Action.vote, selected)),
            ),
          ],
        ],
      ),
    );
  }
}
