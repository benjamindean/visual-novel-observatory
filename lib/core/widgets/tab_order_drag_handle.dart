import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class TabOrderDragHandle extends StatelessWidget {
  const TabOrderDragHandle({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Drag to reorder',
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          SliverReorderableList.of(context).startItemDragReorder(
            index: index,
            event: event,
            // A drag beginning on the grip takes priority over list scrolling.
            recognizer: VerticalMultiDragGestureRecognizer()
              ..gestureSettings = const DeviceGestureSettings(touchSlop: 4),
          );
        },
        child: const SizedBox.square(
          dimension: kMinInteractiveDimension,
          child: Icon(Icons.drag_indicator_rounded),
        ),
      ),
    );
  }
}
