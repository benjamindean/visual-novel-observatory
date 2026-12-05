import 'package:material_ui/material_ui.dart';

import '../../../widgets/detail_section_status.dart';

class VnReleasesLoading extends StatelessWidget {
  const VnReleasesLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 24),
      child: DetailSectionStatus(message: 'Loading releases'),
    );
  }
}
