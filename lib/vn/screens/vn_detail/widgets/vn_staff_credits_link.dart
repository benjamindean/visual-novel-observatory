import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';

class VnStaffCreditsLink extends StatelessWidget {
  const VnStaffCreditsLink({super.key, required this.vnId});

  final String vnId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Material(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(Icons.badge_outlined, color: context.appAccentTeal),
          title: const Text('Staff credits'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push('/staff-credits', extra: vnId),
        ),
      ),
    );
  }
}
