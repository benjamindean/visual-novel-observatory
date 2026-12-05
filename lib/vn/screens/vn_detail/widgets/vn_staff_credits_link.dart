import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../vn_staff_credits/vn_staff_credits_screen.dart';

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
          trailing: const Icon(Icons.keyboard_arrow_up_rounded),
          onTap: () => showAppBottomSheet<void>(
            context,
            builder: (context) => AppListSheet(
              title: 'Staff credits',
              child: VnStaffCreditsList(vnId: vnId),
            ),
          ),
        ),
      ),
    );
  }
}
