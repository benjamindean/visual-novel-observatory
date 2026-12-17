import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_bottom_sheet.dart';
import 'app_empty_state.dart';
import 'manage_tab_tile.dart';
import 'sheet_save_button.dart';
import 'tab_order_drag_handle.dart';

class ManageTabsSheet<Id> extends StatefulWidget {
  const ManageTabsSheet({
    super.key,
    required this.tabs,
    this.buildRow,
  });

  static const title = 'Manage Tabs';

  final Map<Id, String> tabs;
  final Widget Function(Id id, String title, Widget grip)? buildRow;

  static Future<List<Id>?> show<Id>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    unawaited(HapticFeedback.lightImpact());
    return showAppBottomSheet<List<Id>>(context, builder: builder);
  }

  @override
  State<ManageTabsSheet<Id>> createState() => _ManageTabsSheetState<Id>();
}

class _ManageTabsSheetState<Id> extends State<ManageTabsSheet<Id>> {
  late final _order = widget.tabs.keys.toList();

  @override
  void didUpdateWidget(covariant ManageTabsSheet<Id> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _order.removeWhere((id) => !widget.tabs.containsKey(id));
    _order.addAll(widget.tabs.keys.where((id) => !_order.contains(id)));
  }

  @override
  Widget build(BuildContext context) {
    final originalOrder = widget.tabs.keys.toList();
    final hasChanges = _order.indexed.any(
      (entry) => entry.$2 != originalOrder[entry.$1],
    );

    return AppListSheet(
      title: ManageTabsSheet.title,
      child: _order.isEmpty
          ? const AppEmptyState(
              icon: Icons.view_agenda_outlined,
              message: 'No tabs to manage.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    buildDefaultDragHandles: false,
                    proxyDecorator: (child, index, animation) => child,
                    itemCount: _order.length,
                    onReorderItem: (oldIndex, newIndex) {
                      setState(() {
                        _order.insert(newIndex, _order.removeAt(oldIndex));
                      });
                    },
                    itemBuilder: (context, index) {
                      final id = _order[index];
                      final title = widget.tabs[id]!;
                      final grip = TabOrderDragHandle(index: index);

                      return KeyedSubtree(
                        key: ValueKey(id),
                        child:
                            widget.buildRow?.call(id, title, grip) ??
                            ManageTabTile(title: title, grip: grip),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: SheetSaveButton(
                    onPressed: hasChanges
                        ? () => Navigator.pop(context, List<Id>.of(_order))
                        : null,
                  ),
                ),
              ],
            ),
    );
  }
}
