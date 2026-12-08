import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/share_utils.dart';
import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../../theme/app_theme.dart';

class VnGalleryControls extends StatelessWidget {
  const VnGalleryControls({
    super.key,
    required this.index,
    required this.count,
    required this.imageUrl,
  });

  final int index;
  final int count;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final background = context.appBackground.withValues(alpha: 0.65);

    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          contentBottomPadding(context, spacing: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              backgroundColor: background,
              child: IconButton(
                tooltip: 'Close',
                icon: Icon(Icons.close, color: context.appTextPrimary),
                onPressed: () => context.pop(),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${index + 1} / $count',
                style: TextStyle(
                  color: context.appTextPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            CircleAvatar(
              backgroundColor: background,
              child: Builder(
                builder: (context) => IconButton(
                  tooltip: 'Share screenshot',
                  icon: Icon(
                    Icons.share_outlined,
                    color: context.appTextPrimary,
                  ),
                  onPressed: () => shareText(context, imageUrl),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
