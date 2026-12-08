import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

class DetailSectionStatus extends StatelessWidget {
  const DetailSectionStatus.loading({
    super.key,
    required this.message,
  }) : onRetry = null;

  const DetailSectionStatus.error({
    super.key,
    required this.message,
    required VoidCallback this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appSurface,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            if (onRetry == null)
              SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.appAccentTeal,
                ),
              ),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.appTextSecondary,
                ),
              ),
            ),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
