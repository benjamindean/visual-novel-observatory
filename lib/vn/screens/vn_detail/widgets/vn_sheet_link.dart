import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';

class VnSheetLink extends StatelessWidget {
  const VnSheetLink({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = this.subtitle;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Material(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          horizontalTitleGap: 14,
          minVerticalPadding: 12,
          leading: Icon(icon, color: context.appAccentTeal),
          title: Text(title),
          titleTextStyle: theme.textTheme.bodyLarge?.copyWith(
            color: context.appTextPrimary,
            fontWeight: FontWeight.w700,
          ),
          subtitle: subtitle == null ? null : Text(subtitle),
          subtitleTextStyle: theme.textTheme.bodySmall?.copyWith(
            color: context.appTextSecondary,
          ),
          trailing: Icon(
            Icons.keyboard_arrow_up_rounded,
            color: context.appTextSecondary,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
