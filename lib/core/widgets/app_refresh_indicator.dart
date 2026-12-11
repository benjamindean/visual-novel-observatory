import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final RefreshCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      edgeOffset: MediaQuery.paddingOf(context).top,
      onRefresh: onRefresh,
      color: context.appAccentTeal,
      backgroundColor: context.appSurface,
      child: child,
    );
  }
}
