import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/share_utils.dart';
import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/vn_screenshot.dart';
import 'vn_gallery_counter.dart';

class VnGalleryControls extends StatelessWidget {
  const VnGalleryControls({
    super.key,
    required this.index,
    required this.count,
    required this.screenshot,
  });

  final int index;
  final int count;
  final VnScreenshot screenshot;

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
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CircleAvatar(
              backgroundColor: background,
              child: IconButton(
                tooltip: 'Close',
                icon: Icon(Icons.close, color: context.appTextPrimary),
                onPressed: () => context.pop(),
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: VnGalleryCounter(
                  key: ValueKey((index, screenshot)),
                  label: '${index + 1} / $count',
                  release: screenshot.release,
                  background: background,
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
                  onPressed: () => shareText(context, screenshot.url),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
