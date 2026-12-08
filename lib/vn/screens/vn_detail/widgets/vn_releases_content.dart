import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../models/vn_release.dart';
import '../../../utils/vndb_date_display.dart';
import 'vn_releases_sheet.dart';
import 'vn_sheet_link.dart';

class VnReleasesContent extends StatelessWidget {
  const VnReleasesContent({
    super.key,
    required this.vnId,
    required this.releases,
  });

  final String vnId;
  final List<VnRelease> releases;

  @override
  Widget build(BuildContext context) {
    if (releases.isEmpty) {
      return const SizedBox.shrink();
    }

    final count = releases.length;
    final latestReleaseDate = formatVndbDate(releases.first.released);

    return VnSheetLink(
      icon: Icons.inventory_2_outlined,
      title: count == 1 ? '1 release' : '$count releases',
      subtitle: 'Latest: $latestReleaseDate',
      onTap: () => showAppBottomSheet<void>(
        context,
        builder: (context) => VnReleasesSheet(vnId: vnId, releases: releases),
      ),
    );
  }
}
