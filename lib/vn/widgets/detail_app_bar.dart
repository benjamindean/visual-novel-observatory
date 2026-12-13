import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_back_button.dart';
import '../../theme/app_theme.dart';

class DetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DetailAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    this.titleIcon,
  });

  final String title;
  final String? subtitle;
  final Widget? titleIcon;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: const AppBackButton(),
      backgroundColor: context.appBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              ?titleIcon,
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(height: 1.15),
                ),
              ),
            ],
          ),
          if (subtitle case final String label)
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.appTileSubtitle.copyWith(height: 1.2),
            ),
        ],
      ),
    );
  }
}
