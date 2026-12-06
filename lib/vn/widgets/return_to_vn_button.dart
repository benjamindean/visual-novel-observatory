import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const vnDetailRouteName = 'visualNovelDetail';

class ReturnToVnButton extends StatelessWidget {
  const ReturnToVnButton({super.key});

  static bool _hasNovelPage(BuildContext context) {
    final configuration = GoRouter.maybeOf(context)
        ?.routerDelegate
        .currentConfiguration;

    return configuration?.matches.any(
          (match) =>
              match is RouteMatch && match.route.name == vnDetailRouteName,
        ) ??
        false;
  }

  static double bottomInsetOf(BuildContext context) =>
      _hasNovelPage(context) ? kMinInteractiveDimension : 0;

  @override
  Widget build(BuildContext context) {
    if (!_hasNovelPage(context)) {
      return const SizedBox.shrink();
    }

    return SizedBox.square(
      dimension: kMinInteractiveDimension,
      child: Center(
        child: FloatingActionButton.small(
          heroTag: null,
          tooltip: 'Back to visual novel',
          elevation: 3,
          shape: const CircleBorder(),
          onPressed: () => Navigator.popUntil(
            context,
            ModalRoute.withName(vnDetailRouteName),
          ),
          child: const Icon(Icons.arrow_back_rounded),
        ),
      ),
    );
  }
}
