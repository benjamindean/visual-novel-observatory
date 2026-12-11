import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/app_storage.dart';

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

  Future<void> save(List<int> order, int selectedLabelId) async {
    await AppStorage.mainBox.putAll({
      _orderKey: order,
      'settings_last_library_label_id': selectedLabelId,
    });
    if (ref.mounted) {
      state = order;
    }
  }
}
