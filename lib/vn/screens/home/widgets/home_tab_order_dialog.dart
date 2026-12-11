import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/tab_order_dialog.dart';
import '../../../providers/home_tab_providers.dart';
import 'home_filter_swipe_row.dart';

class HomeTabOrderDialog extends ConsumerWidget {
  const HomeTabOrderDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = {
      for (final tab in ref.watch(homeTabsProvider).reorderableTabs)
        tab.id: tab,
    };

    return TabOrderDialog<String>(
      tabs: tabs.map((id, tab) => MapEntry(id, tab.title)),
      wrapRow: (id, child) {
        final tab = tabs[id]!;

        return tab.isCustom
            ? HomeFilterSwipeRow(tab: tab, child: child)
            : child;
      },
    );
  }
}
