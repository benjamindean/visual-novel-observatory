import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../auth/providers/auth_provider.dart';
import '../../../../core/utils/error_utils.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../providers/vn_ulist_providers.dart';

class LibraryRefreshIndicator extends ConsumerWidget {
  const LibraryRefreshIndicator({super.key, required this.builder});

  final Widget Function(ScrollPhysics physics, Widget refreshSliver) builder;

  Future<void> _sync(BuildContext context, WidgetRef ref) async {
    if (ref.read(authProvider).value?.isAuthenticated != true ||
        ref.read(userUlistIsLoadingProvider)) {
      return;
    }

    try {
      await ref.read(userUlistProvider.notifier).syncUserListAndData();
    } catch (error) {
      final message = cleanErrorMessage(error);

      if (context.mounted && message != vndbConnectionMessage) {
        showAppToast(context, message, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppRefreshIndicator(
      onRefresh: () => _sync(context, ref),
      builder: builder,
    );
  }
}
