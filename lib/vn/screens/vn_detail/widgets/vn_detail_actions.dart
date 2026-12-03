import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../auth/providers/auth_provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/visual_novel.dart';
import '../../../providers/vn_providers.dart';
import '../../../widgets/connect_vndb_button.dart';
import 'action_button.dart';
import 'vn_detail_labels_sheet.dart';
import 'vn_detail_user_action_button.dart';
import 'vn_detail_vote_sheet.dart';

class VnDetailActions extends ConsumerWidget {
  const VnDetailActions({
    super.key,
    required this.vn,
  });

  final VisualNovel vn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(
      authProvider.select(
        (state) => (
          isAuthenticated: state.value?.isAuthenticated ?? false,
          canWriteList: state.value?.canWriteList ?? false,
        ),
      ),
    );

    if (!auth.isAuthenticated) {
      return Row(
        children: [
          const Expanded(
            child: ConnectVndbButton(),
          ),
          const SizedBox(width: 12),
          ActionButton(
            icon: Icons.share_outlined,
            onTap: () => _shareVn(vn),
          ),
        ],
      );
    }

    final ulistState = ref.watch(vnUlistProvider(vn.id));
    final activeLabelsCount =
        ulistState.entry?.labels.where((id) => id != 0 && id != 7).length ?? 0;
    final vote = ulistState.entry?.vote;

    ref.listen<VnUlistState>(vnUlistProvider(vn.id), (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('VNDB Error: ${next.errorMessage}'),
            backgroundColor: context.colorScheme.error,
          ),
        );
      }
    });

    return Row(
      children: [
        Expanded(
          child: VnDetailUserActionButton(
            icon: Icons.label_outline_rounded,
            label: ulistState.entry != null && activeLabelsCount > 0
                ? 'Labels'
                : 'My Labels',
            badge: activeLabelsCount > 0 ? '$activeLabelsCount' : null,
            isLoading: ulistState.isLoading,
            onPressed: auth.canWriteList
                ? () => showVnLabelsSheet(context, vn)
                : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: VnDetailUserActionButton(
            icon: Icons.star_outline_rounded,
            label: vote != null ? 'Vote' : 'My Vote',
            badge: vote != null ? (vote / 10).toStringAsFixed(1) : null,
            isLoading: ulistState.isLoading,
            onPressed: auth.canWriteList
                ? () => showVnVoteSheet(context, vn)
                : null,
          ),
        ),
        const SizedBox(width: 12),
        ActionButton(
          icon: Icons.share_outlined,
          onTap: () => _shareVn(vn),
        ),
      ],
    );
  }

  void _shareVn(VisualNovel vn) {
    SharePlus.instance.share(
      ShareParams(
        text: 'https://vndb.org/${vn.id}',
      ),
    );
  }
}
