import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../utils/image_cache_size.dart';
import 'cached_app_image.dart';

class CharacterPortrait extends StatelessWidget {
  const CharacterPortrait({
    super.key,
    required this.imageUrl,
    required this.shouldBlur,
    required this.width,
    required this.height,
  });

  // Match the cast and profile thumbnails so they share a decoded image.
  static const profileWidth = 112.0;

  final String? imageUrl;
  final bool shouldBlur;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (url != null)
            CachedAppImage(
              imageUrl: url,
              width: width,
              height: height,
              alignment: Alignment.topCenter,
              shouldBlur: shouldBlur,
              blurSigma: 40,
              memCacheWidth: thumbnailCacheWidth(
                width,
                MediaQuery.devicePixelRatioOf(context),
              ),
            )
          else
            ColoredBox(
              color: context.appSearchField,
              child: Icon(
                Icons.person_outline_rounded,
                color: context.appTextMuted,
              ),
            ),
          if (url != null && shouldBlur)
            ColoredBox(
              color: context.appBackground.withValues(alpha: 0.65),
              child: Icon(
                Icons.visibility_off_rounded,
                color: context.appTextPrimary.withValues(alpha: 0.7),
              ),
            ),
        ],
      ),
    );
  }
}
