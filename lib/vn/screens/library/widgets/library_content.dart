import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/app_navigation_scope.dart';
import '../../../../core/storage/app_storage.dart';
import '../../../../core/utils/tab_order.dart';
import '../../../models/vndb_label.dart';
import '../../../providers/library_tab_order_provider.dart';
import '../../../providers/vn_providers.dart';
import 'library_data_view.dart';
import 'library_label_utils.dart';
import 'library_loading_view.dart';
import 'library_tab_change_listener.dart';

class LibraryContent extends ConsumerWidget {
  const LibraryContent({super.key, required this.userId});

  final String userId;

  int _initialIndexFor(List<VndbLabel> activeLabels) {
    if (activeLabels.isEmpty) {
      return 0;
    }

    final lastLabelId =
        AppStorage.mainBox.get('settings_last_library_label_id') as int?;

    if (lastLabelId == null) {
      return 0;
    }

    final savedIndex = activeLabels.indexWhere(
      (label) => label.id == lastLabelId,
    );

    return savedIndex == -1 ? 0 : savedIndex;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = ref.watch(ulistLabelsProvider);
    final order = ref.watch(libraryTabOrderProvider(userId));
    final activeLabels = applyTabOrder(
      filterVisibleLibraryLabels(labels),
      order,
      (label) => label.id,
    );
    if (activeLabels.isEmpty && ref.watch(userUlistIsLoadingProvider)) {
      return const LibraryLoadingView();
    }

    final initialIndex = _initialIndexFor(activeLabels);
    final tabKey = ValueKey(activeLabels.map((label) => label.id).join(','));

    return DefaultTabController(
      key: tabKey,
      length: activeLabels.isEmpty ? 1 : activeLabels.length,
      initialIndex: initialIndex,
      child: LibraryTabChangeListener(
        activeLabels: activeLabels,
        child: Scaffold(
          bottomNavigationBar: activeLabels.isEmpty
              ? AppNavigationScope.barOf(context)
              : null,
          body: SafeArea(
            top: false,
            bottom: false,
            child: LibraryDataView(
              activeLabels: activeLabels,
              onReorder: (order, selectedId) => ref
                  .read(libraryTabOrderProvider(userId).notifier)
                  .save(order, selectedId),
            ),
          ),
        ),
      ),
    );
  }
}
