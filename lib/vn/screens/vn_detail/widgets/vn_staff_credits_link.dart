import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../vn_staff_credits/vn_staff_credits_screen.dart';
import 'vn_sheet_link.dart';

class VnStaffCreditsLink extends StatelessWidget {
  const VnStaffCreditsLink({super.key, required this.vnId});

  final String vnId;

  @override
  Widget build(BuildContext context) {
    return VnSheetLink(
      icon: Icons.badge_outlined,
      title: 'Staff credits',
      onTap: () => showAppBottomSheet<void>(
        context,
        builder: (context) => AppListSheet(
          title: 'Staff credits',
          child: VnStaffCreditsList(vnId: vnId),
        ),
      ),
    );
  }
}
