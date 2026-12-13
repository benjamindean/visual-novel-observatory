import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/manage_tabs_sheet.dart';
import '../../../vn/providers/library_tab_order_provider.dart';
import '../../../vn/providers/vn_ulist_providers.dart';
import '../../../vn/screens/home/widgets/home_manage_tabs_sheet.dart';
import '../../../vn/screens/library/widgets/library_manage_tabs_sheet.dart';
import 'settings_card.dart';

class LayoutSettingsCard extends ConsumerWidget {
  const LayoutSettingsCard({super.key});

  Future<void> _manageLibraryTabs(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authProvider).value;
    final userId = auth?.isAuthenticated == true ? auth?.userId : null;
    final order = await ManageTabsSheet.show<int>(
      context,
      builder: (_) => userId == null
          ? const AppListSheet(
              title: ManageTabsSheet.title,
              child: AppEmptyState(
                icon: Icons.library_books_outlined,
                message: 'Connect your VNDB profile to manage Library tabs.',
              ),
            )
          : Consumer(
              builder: (context, ref, _) {
                final labels = ref.watch(orderedLibraryLabelsProvider(userId));

                if (labels.isEmpty && ref.watch(userUlistIsLoadingProvider)) {
                  return const AppListSheet(
                    title: ManageTabsSheet.title,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                return LibraryManageTabsSheet(labels: labels);
              },
            ),
    );

    if (order != null &&
        userId != null &&
        context.mounted &&
        ref.read(authProvider).value?.userId == userId) {
      await ref.read(libraryTabOrderProvider(userId).notifier).save(order);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsCard(
      children: [
        ListTile(
          leading: const Icon(Icons.home_outlined),
          title: const Text('Manage Home Tabs'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => HomeManageTabsSheet.show(context, ref),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.library_books_outlined),
          title: const Text('Manage Library Tabs'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _manageLibraryTabs(context, ref),
        ),
      ],
    );
  }
}
