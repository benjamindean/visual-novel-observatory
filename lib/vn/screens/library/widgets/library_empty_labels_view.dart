import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import 'library_refresh_indicator.dart';
import 'library_status_scroll_view.dart';

class LibraryEmptyLabelsView extends StatelessWidget {
  const LibraryEmptyLabelsView({super.key});

  @override
  Widget build(BuildContext context) {
    return LibraryRefreshIndicator(
      builder: (physics, refreshSliver) => LibraryStatusScrollView(
        physics: physics,
        refreshSliver: refreshSliver,
        message: 'No saved labels.',
        icon: Icons.label_outline_rounded,
        messageColor: context.appTextMuted,
      ),
    );
  }
}
