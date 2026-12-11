import 'package:material_ui/material_ui.dart';

class TabOrderDialog<Id> extends StatefulWidget {
  const TabOrderDialog({super.key, required this.tabs});

  final Map<Id, String> tabs;

  static Future<List<Id>?> show<Id>(
    BuildContext context,
    Map<Id, String> tabs,
  ) {
    return showDialog<List<Id>>(
      context: context,
      builder: (context) => TabOrderDialog<Id>(tabs: tabs),
    );
  }

  @override
  State<TabOrderDialog<Id>> createState() => TabOrderDialogState<Id>();
}

class TabOrderDialogState<Id> extends State<TabOrderDialog<Id>> {
  late final _order = widget.tabs.keys.toList();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reorder tabs'),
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

            return ListTile(
              key: ValueKey(id),
              title: Text(widget.tabs[id]!),
              trailing: ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.drag_handle_rounded),
                ),
              ),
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
          onPressed: () => Navigator.pop(context, _order),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
