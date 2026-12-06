import 'package:material_ui/material_ui.dart';

class AppNavigationScope extends InheritedWidget {
  const AppNavigationScope({
    super.key,
    required this.navigationBar,
    required super.child,
  });

  static const defaultBarHeight = 80.0;

  final NavigationBar navigationBar;

  static NavigationBar? barOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppNavigationScope>()
      ?.navigationBar;

  static double heightOf(BuildContext context) {
    final bar = barOf(context);

    if (bar == null) {
      return 0;
    }

    return (bar.height ?? defaultBarHeight) +
        MediaQuery.paddingOf(context).bottom;
  }

  @override
  bool updateShouldNotify(AppNavigationScope oldWidget) =>
      navigationBar != oldWidget.navigationBar;
}
