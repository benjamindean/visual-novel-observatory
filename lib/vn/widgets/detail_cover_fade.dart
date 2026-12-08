import 'package:material_ui/material_ui.dart';

class DetailCoverFade extends StatelessWidget {
  const DetailCoverFade({super.key, required this.backgroundColor});

  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [backgroundColor.withValues(alpha: 0), backgroundColor],
            stops: const [0.5, 0.98],
          ),
        ),
      ),
    );
  }
}
