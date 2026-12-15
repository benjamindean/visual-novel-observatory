import 'package:material_ui/material_ui.dart';

/// Equal-width columns that stack when the scaled contents need more room.
class AdaptiveRow extends StatelessWidget {
  const AdaptiveRow({
    super.key,
    required this.children,
    required this.minItemWidth,
    required this.spacing,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available =
            constraints.maxWidth - spacing * (children.length - 1);

        if (available < minItemWidth * children.length) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing,
            children: children,
          );
        }

        return Row(
          spacing: spacing,
          children: [for (final item in children) Expanded(child: item)],
        );
      },
    );
  }
}
