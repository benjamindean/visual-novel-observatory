import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/home_tab_providers.dart';
import '../home_create_filter_screen.dart';
import 'home_filter_swipe_action.dart';
import 'remove_home_filter_dialog.dart';

class HomeFilterSwipeRow extends ConsumerWidget {
  const HomeFilterSwipeRow({
    super.key,
    required this.tab,
    required this.child,
  });

  final HomeTabDefinition tab;
  final Widget child;

  Future<void> _edit(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => HomeCreateFilterScreen(tabId: tab.id),
      ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final remove = await showRemoveHomeFilterDialog(context, tab.title);

    if (remove && context.mounted) {
      await ref.read(homeTabsProvider.notifier).removeCustomTab(tab.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      customSemanticsActions: {
        const CustomSemanticsAction(label: 'Edit filter'): () =>
            unawaited(_edit(context)),
        const CustomSemanticsAction(label: 'Remove filter'): () =>
            unawaited(_remove(context, ref)),
      },
      child: Dismissible(
        key: ValueKey(tab.id),
        direction: DismissDirection.horizontal,
        background: HomeFilterSwipeAction(
          alignment: AlignmentDirectional.centerStart,
          label: 'Edit',
          icon: Icons.edit_outlined,
          color: colors.secondaryContainer,
          foregroundColor: colors.onSecondaryContainer,
        ),
        secondaryBackground: HomeFilterSwipeAction(
          alignment: AlignmentDirectional.centerEnd,
          label: 'Remove',
          icon: Icons.delete_outline_rounded,
          color: colors.errorContainer,
          foregroundColor: colors.onErrorContainer,
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            await _edit(context);
          } else {
            await _remove(context, ref);
          }

          return false;
        },
        child: child,
      ),
    );
  }
}
