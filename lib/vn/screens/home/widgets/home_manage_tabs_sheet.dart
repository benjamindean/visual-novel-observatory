import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/manage_tab_tile.dart';
import '../../../../core/widgets/manage_tabs_sheet.dart';
import '../../../providers/home_tab_providers.dart';
import 'home_filter_swipe_row.dart';

class HomeManageTabsSheet extends ConsumerWidget {
  const HomeManageTabsSheet({super.key});

  static Future<void> show(BuildContext context, WidgetRef ref) async {
    final order = await ManageTabsSheet.show<String>(
      context,
      builder: (_) => const HomeManageTabsSheet(),
    );

    if (order != null && context.mounted) {
      await ref.read(homeTabsProvider.notifier).reorderTabs(order);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = {
      for (final tab in ref.watch(homeTabsProvider).reorderableTabs)
        tab.id: tab,
    };

    return ManageTabsSheet<String>(
      tabs: tabs.map((id, tab) => MapEntry(id, tab.title)),
      buildRow: (id, title, grip) {
        final tab = tabs[id]!;

        return tab.isCustom
            ? HomeFilterSwipeRow(tab: tab, grip: grip)
            : ManageTabTile(title: title, grip: grip);
      },
    );
  }
}
