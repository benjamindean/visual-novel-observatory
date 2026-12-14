import 'package:material_ui/material_ui.dart';

import '../../widgets/app_search_input.dart';

class FilterPickerBody extends StatelessWidget {
  const FilterPickerBody({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hintText,
    required this.child,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: child),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
