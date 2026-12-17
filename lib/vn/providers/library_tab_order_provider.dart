import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/app_storage.dart';
import '../../core/utils/tab_order.dart';
import '../models/vndb_label.dart';
import '../utils/library_label_utils.dart';
import 'vn_ulist_providers.dart';

final orderedLibraryLabelsProvider = Provider.autoDispose
    .family<List<VndbLabel>, String>((ref, userId) {
      final labels = ref.watch(ulistLabelsProvider);
      final order = ref.watch(libraryTabOrderProvider(userId));

      return applyTabOrder(
        [
          ...filterVisibleLibraryLabels(labels),
          const VndbLabel(id: 7, label: 'Voted'),
        ],
        order,
        (label) => label.id,
      );
    });

final libraryTabOrderProvider = NotifierProvider.autoDispose
    .family<LibraryTabOrderNotifier, List<int>, String>(
      LibraryTabOrderNotifier.new,
    );

class LibraryTabOrderNotifier extends Notifier<List<int>> {
  LibraryTabOrderNotifier(this.userId);

  final String userId;

  String get _orderKey => 'library_tab_order_$userId';

  @override
  List<int> build() =>
      (AppStorage.mainBox.get(_orderKey) as List?)?.whereType<int>().toList() ??
      const [];

  Future<void> save(List<int> order, [int? selectedLabelId]) async {
    await AppStorage.mainBox.putAll({
      _orderKey: order,
      'settings_last_library_label_id': ?selectedLabelId,
    });
    if (ref.mounted) {
      state = order;
    }
  }
}
