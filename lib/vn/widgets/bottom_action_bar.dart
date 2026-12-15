import 'package:material_ui/material_ui.dart';

import '../../core/widgets/content_bottom_padding.dart';
import '../../theme/app_theme.dart';

class BottomActionBar extends StatelessWidget {
  const BottomActionBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.badgeCount,
    this.secondaryAction,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final int? badgeCount;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    final foregroundColor = context.colorScheme.onPrimary;
    final visibleBadgeCount = badgeCount ?? 0;

    final primaryAction = ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: context.appAccentTeal,
        foregroundColor: foregroundColor,
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: foregroundColor,
            ),
            const SizedBox(width: 8.0),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
              ),
            ),
          ),
          if (visibleBadgeCount > 0) ...[
            const SizedBox(width: 8.0),
            Container(
              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: foregroundColor.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: foregroundColor.withValues(alpha: 0.28),
                ),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  '$visibleBadgeCount',
                  style: TextStyle(
                    color: foregroundColor,
                    fontSize: 11.0,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return ColoredBox(
      color: context.colorScheme.surfaceContainerHigh,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            contentBottomPadding(context, spacing: 12),
          ),
          child: secondaryAction == null
              ? primaryAction
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      Expanded(child: secondaryAction!),
                      Expanded(child: primaryAction),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
