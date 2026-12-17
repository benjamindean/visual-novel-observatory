import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../utils/vndb_content_sensitivity.dart';
import '../../../widgets/cached_app_image.dart';
import '../../../widgets/reveal_image_button.dart';

class VnGalleryImagePage extends StatelessWidget {
  const VnGalleryImagePage({
    super.key,
    required this.imageUrl,
    required this.imageSize,
    required this.shouldBlur,
    required this.reasons,
    required this.onReveal,
  });

  final String imageUrl;
  final Size imageSize;
  final bool shouldBlur;
  final List<VndbContentSensitivityReason> reasons;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    if (!shouldBlur) {
      return CachedAppImage(
        imageUrl: imageUrl,
        fit: BoxFit.contain,
        maxWidthDiskCache: null,
        maxHeightDiskCache: null,
        placeholderIconSize: 64.0,
        placeholderBackgroundColor: Colors.transparent,
        errorBackgroundColor: Colors.transparent,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: imageSize.width,
              height: imageSize.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedAppImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    shouldBlur: true,
                    blurSigma: 100.0,
                    placeholderIconSize: 64.0,
                    placeholderBackgroundColor: Colors.transparent,
                    errorBackgroundColor: Colors.transparent,
                  ),
                  ColoredBox(
                    color: context.appBackground.withValues(alpha: 0.65),
                  ),
                ],
              ),
            ),
          ),
        ),
        Center(
          child: SafeArea(
            bottom: false,
            minimum: const EdgeInsets.symmetric(horizontal: 24),
            child: RevealImageButton(
              reasons: reasons,
              onPressed: onReveal,
            ),
          ),
        ),
      ],
    );
  }
}
