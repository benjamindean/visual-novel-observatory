import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import '../../theme/app_theme.dart';

void showAppToast(
  BuildContext context,
  String message, {
  bool isError = false,
  IconData? icon,
}) {
  toastification.dismissAll(delayForAnimation: false);
  toastification.show(
    alignment: Alignment.topCenter,
    direction: Directionality.of(context),
    style: ToastificationStyle.flat,
    type: isError ? ToastificationType.error : ToastificationType.info,
    description: Semantics(
      liveRegion: true,
      child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
    ),
    icon: Icon(
      icon ?? (isError ? Icons.error_outline_rounded : Icons.info_outline),
    ),
    primaryColor: isError ? context.colorScheme.error : context.appAccentTeal,
    backgroundColor: context.colorScheme.surfaceContainerHigh,
    borderSide: BorderSide.none,
    boxShadow: [
      BoxShadow(
        color: context.colorScheme.shadow.withValues(alpha: 0.18),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ],
    foregroundColor: context.appTextPrimary,
    borderRadius: BorderRadius.circular(16),
    showProgressBar: false,
    closeButton: ToastCloseButton(
      buttonBuilder: (context, onClose) => IconButton(
        tooltip: 'Dismiss notification',
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.close_rounded, size: 20),
        onPressed: onClose,
      ),
    ),
    autoCloseDuration: MediaQuery.accessibleNavigationOf(context)
        ? null
        : const Duration(seconds: 5),
    animationDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180),
  );
}
