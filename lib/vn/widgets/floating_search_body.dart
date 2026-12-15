import 'package:material_ui/material_ui.dart';

import '../../core/widgets/content_bottom_padding.dart';
import 'app_search_input.dart';

class FloatingSearchBody extends StatelessWidget {
  const FloatingSearchBody({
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

  static const _gap = 8.0;

  /// Input padding, one scaled line and the gap below the field.
  /// The scaffold and paged views already account for the system inset.
  static double bottomInsetOf(BuildContext context) =>
      32 + MediaQuery.textScalerOf(context).scale(16) * 1.5 + _gap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          Positioned(
            left: 16,
            right: 16,
            bottom: contentBottomPadding(context, spacing: _gap),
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
