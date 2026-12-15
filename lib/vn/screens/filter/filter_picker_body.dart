import 'package:material_ui/material_ui.dart';

import '../../widgets/floating_search_body.dart';

class FilterPickerBody extends StatelessWidget {
  const FilterPickerBody({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hintText,
    required this.itemCount,
    required this.itemBuilder,
    required this.emptyState,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final Widget emptyState;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = FloatingSearchBody.bottomInsetOf(context) + 8;

    return FloatingSearchBody(
      controller: controller,
      onChanged: onChanged,
      hintText: hintText,
      child: itemCount == 0
          ? Padding(
              padding: EdgeInsets.only(bottom: bottomPadding),
              child: emptyState,
            )
          : ListView.builder(
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding),
              itemCount: itemCount,
              itemBuilder: itemBuilder,
            ),
    );
  }
}
