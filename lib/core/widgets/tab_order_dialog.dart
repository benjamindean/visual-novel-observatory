import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tab_order_drag_handle.dart';

class TabOrderDialog<Id> extends StatefulWidget {
  const TabOrderDialog({
    super.key,
    required this.tabs,
    this.wrapRow,
  });

  final Map<Id, String> tabs;
  final Widget Function(Id, Widget)? wrapRow;

  static Future<List<Id>?> show<Id>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    unawaited(HapticFeedback.lightImpact());
    return showDialog<List<Id>>(
      context: context,
      builder: builder,
    );
  }

  @override
  State<TabOrderDialog<Id>> createState() => TabOrderDialogState<Id>();
}

class TabOrderDialogState<Id> extends State<TabOrderDialog<Id>> {
  late final _order = widget.tabs.keys.toList();

  @override
  void didUpdateWidget(covariant TabOrderDialog<Id> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _order.removeWhere((id) => !widget.tabs.containsKey(id));
    _order.addAll(widget.tabs.keys.where((id) => !_order.contains(id)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reorder tabs'),
      titlePadding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 0),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: SizedBox(
        width: 360,
        child: ReorderableListView.builder(
          shrinkWrap: true,
          buildDefaultDragHandles: false,
          itemCount: _order.length,
          onReorderItem: (oldIndex, newIndex) {
            setState(() => _order.insert(newIndex, _order.removeAt(oldIndex)));
          },
          itemBuilder: (context, index) {
            final id = _order[index];
            final row = ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(widget.tabs[id]!),
              trailing: TabOrderDragHandle(index: index),
            );

            return KeyedSubtree(
              key: ValueKey(id),
              child: widget.wrapRow?.call(id, row) ?? row,
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, List<Id>.of(_order)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
