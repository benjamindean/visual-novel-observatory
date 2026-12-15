import 'package:material_ui/material_ui.dart';

import '../../widgets/app_search_input.dart';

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

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    // Reserve the input's vertical padding and one scaled line at the list end.
    final inputHeight = 32 + MediaQuery.textScalerOf(context).scale(16) * 1.5;
    final bottomPadding = inputHeight + 2 * _gap;

    return SafeArea(
      top: false,
      bottom: false,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (itemCount == 0)
            Padding(
              padding: EdgeInsets.only(bottom: bottomPadding),
              child: emptyState,
            )
          else
            ListView.builder(
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding),
              itemCount: itemCount,
              itemBuilder: itemBuilder,
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: _gap,
            child: AppSearchInput(
              controller: controller,
              onChanged: onChanged,
              hintText: hintText,
            ),
          ),
        ],
      ),
    );
  }
}
