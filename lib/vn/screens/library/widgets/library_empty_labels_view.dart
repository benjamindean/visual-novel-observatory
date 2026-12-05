import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/error_utils.dart';
import '../../../../theme/app_theme.dart';
import '../../../providers/vn_providers.dart';
import 'library_status_scroll_view.dart';

class LibraryEmptyLabelsView extends ConsumerWidget {
  const LibraryEmptyLabelsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      color: context.appAccentTeal,
      backgroundColor: context.appSurface,
      onRefresh: () async {
        try {
          await ref.read(userUlistProvider.notifier).fetchAllEntries();
        } catch (error) {
          final message = cleanErrorMessage(error);

          if (context.mounted && message != vndbConnectionMessage) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        }
      },
      child: LibraryStatusScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        message: 'No saved labels.',
        messageColor: context.appTextMuted,
      ),
    );
  }
}
