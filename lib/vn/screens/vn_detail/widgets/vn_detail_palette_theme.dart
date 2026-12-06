import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../settings/providers/settings_provider.dart';
import '../../../models/visual_novel.dart';
import '../../../utils/vndb_content_sensitivity.dart';
import '../providers/vn_cover_palette_provider.dart';

class VnDetailPaletteTheme extends ConsumerWidget {
  const VnDetailPaletteTheme({
    super.key,
    required this.vn,
    required this.child,
  });

  final VisualNovel vn;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(
      settingsProvider.select(
        (settings) => (
          useCoverColorScheme: settings.useCoverColorScheme,
          blurSexualContent: settings.blurSexualContent,
          blurViolentContent: settings.blurViolentContent,
        ),
      ),
    );
    final imageUrl = vn.imageUrl;
    final isCoverSensitive = isSensitiveVndbContent(
      sexual: vn.imageSexual,
      violence: vn.imageViolence,
      blurSexualContent: settings.blurSexualContent,
      blurViolentContent: settings.blurViolentContent,
    );

    final baseTheme = Theme.of(context);
    final palette =
        settings.useCoverColorScheme &&
            imageUrl != null &&
            imageUrl.isNotEmpty &&
            !isCoverSensitive
        ? ref.watch(vnCoverPaletteProvider(imageUrl)).asData?.value
        : null;

    // Keep the scroll view mounted and apply the colors in one update.
    return Theme(
      data: palette?.applyTo(baseTheme) ?? baseTheme,
      child: child,
    );
  }
}
