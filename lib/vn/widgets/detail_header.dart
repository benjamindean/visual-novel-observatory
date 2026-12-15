import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/visual_novel.dart';
import '../providers/title_preference_provider.dart';
import '../utils/vndb_content_sensitivity.dart';
import 'cached_app_image.dart';
import 'detail_cover_fade.dart';
import 'image_placeholder.dart';
import 'reveal_image_button.dart';
import 'vn_titles_sheet.dart';
import '../../theme/app_theme.dart';
import '../../core/widgets/app_bottom_sheet.dart';
import '../../core/widgets/app_back_button.dart';
import '../../settings/providers/settings_provider.dart';

class DetailHeader extends ConsumerStatefulWidget {
  final VisualNovel vn;
  final Widget? trailing;

  const DetailHeader({super.key, required this.vn, this.trailing});

  @override
  ConsumerState<DetailHeader> createState() {
    return DetailHeaderState();
  }
}

class DetailHeaderState extends ConsumerState<DetailHeader> {
  bool _isImageRevealed = false;

  @override
  void didUpdateWidget(covariant DetailHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vn.id != widget.vn.id ||
        oldWidget.vn.imageUrl != widget.vn.imageUrl) {
      _isImageRevealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contentSettings = ref.watch(
      settingsProvider.select(
        (settings) => (
          disableExplicitContent: settings.disableExplicitContent,
          blurSexualContent: settings.blurSexualContent,
          blurViolentContent: settings.blurViolentContent,
        ),
      ),
    );
    final vn = widget.vn;
    final title = ref.watch(titlePreferenceProvider).forNovel(vn);
    final alternative = vn.altTitle == title ? vn.title : vn.altTitle;
    final hasMultipleTitles = vn.titles.length > 1;

    final hiddenReasons = vndbContentSensitivityReasons(
      sexual: vn.imageSexual,
      violence: vn.imageViolence,
      blurSexualContent: contentSettings.blurSexualContent,
      blurViolentContent: contentSettings.blurViolentContent,
    );
    final canRevealHiddenImage = !contentSettings.disableExplicitContent;
    final shouldBlur =
        hiddenReasons.isNotEmpty &&
        (!canRevealHiddenImage || !_isImageRevealed);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (vn.imageUrl case final String imageUrl) ...[
          CachedAppImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            shouldBlur: shouldBlur,
            blurSigma: 40.0,
            placeholderIconSize: 64.0,
          ),
          if (shouldBlur)
            ColoredBox(color: context.appBackground.withValues(alpha: 0.65)),
          DetailCoverFade(backgroundColor: context.appBackground),
          if (shouldBlur)
            Center(
              child: RevealImageButton(
                reasons: hiddenReasons,
                onPressed: () => setState(() => _isImageRevealed = true),
              ),
            ),
        ] else
          const ImagePlaceholder(iconSize: 64),

        PositionedDirectional(
          top: 16,
          start: 16,
          end: 16,
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.black45,
                  radius: 24,
                  child: AppBackButton(color: Colors.white),
                ),
                const Spacer(),
                ?widget.trailing,
              ],
            ),
          ),
        ),

        // Text & metadata details at the bottom of the poster
        Positioned(
          bottom: 8,
          left: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: hasMultipleTitles
                    ? () => _showTitlesSheet(context, vn.titles)
                    : null,
                behavior: HitTestBehavior.opaque,
                child: Text(
                  title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),

              // Alternative original title
              if (alternative != null && alternative != title)
                Text(
                  alternative,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: context.appTextSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              if (vn.aliases.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  vn.aliases.join(", "),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: context.appTextSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showTitlesSheet(BuildContext context, List<VnTitle> titles) {
    showAppBottomSheet<void>(
      context,
      builder: (context) {
        return VnTitlesSheet(titles: titles);
      },
    );
  }
}
