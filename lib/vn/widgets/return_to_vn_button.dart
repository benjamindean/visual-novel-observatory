import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const vnDetailRouteName = 'visualNovelDetail';

class ReturnToVnButton extends StatelessWidget {
  const ReturnToVnButton({super.key});

  @override
  Widget build(BuildContext context) {
    final configuration = GoRouter.maybeOf(context)
        ?.routerDelegate
        .currentConfiguration;
    final hasNovelPage =
        configuration?.matches.any(
          (match) =>
              match is RouteMatch && match.route.name == vnDetailRouteName,
        ) ??
        false;

    if (!hasNovelPage) {
      return const SizedBox.shrink();
    }

    return IconButton(
      tooltip: 'Back to visual novel',
      icon: const Icon(Icons.menu_book_outlined),
      onPressed: () => Navigator.popUntil(
        context,
        ModalRoute.withName(vnDetailRouteName),
      ),
    );
  }
}
