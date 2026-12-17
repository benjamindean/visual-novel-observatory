import 'package:material_ui/material_ui.dart';

class HomeFilterSwipeAction extends StatelessWidget {
  const HomeFilterSwipeAction({
    super.key,
    required this.alignment,
    required this.label,
    required this.icon,
    required this.color,
    required this.foregroundColor,
  });

  final AlignmentDirectional alignment;
  final String label;
  final IconData icon;
  final Color color;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Align(
          alignment: alignment,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: foregroundColor),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: foregroundColor)),
            ],
          ),
        ),
      ),
    );
  }
}
