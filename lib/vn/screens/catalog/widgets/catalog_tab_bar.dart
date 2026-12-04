import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../models/vndb_catalog.dart';

class CatalogTabBar extends StatelessWidget {
  const CatalogTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appSurface,
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: context.appAccentTeal,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: context.appAccentTeal,
        unselectedLabelColor: context.appTextMuted,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        tabs: [
          for (final kind in CatalogKind.values) Tab(text: kind.label),
        ],
      ),
    );
  }
}
