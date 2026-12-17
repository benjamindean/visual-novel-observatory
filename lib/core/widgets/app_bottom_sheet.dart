import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'app_sheet_header.dart';
import 'sheet_frame_scheduler.dart';

Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  Color? backgroundColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: backgroundColor ?? context.appBackground,
    showDragHandle: false,
    builder: (context) {
      final child = builder(context);

      if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
        return child;
      }

      return SheetFrameScheduler(child: child);
    },
  );
}

class AppListSheet extends StatelessWidget {
  const AppListSheet({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final Widget child;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.78,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(title: title, subtitle: subtitle),
          Expanded(child: child),
        ],
      ),
    );
  }
}
