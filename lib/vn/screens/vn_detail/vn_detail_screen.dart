import '../../../core/widgets/app_back_button.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/visual_novel.dart';
import '../../providers/title_preference_provider.dart';
import '../../providers/vn_providers.dart';
import '../../../theme/app_theme.dart';
import '../../widgets/detail_section_status.dart';
import 'widgets/vn_detail_content.dart';

class VnDetailScreen extends ConsumerWidget {
  final VisualNovel vn;

  const VnDetailScreen({super.key, required this.vn});

  bool _isVnIncomplete(VisualNovel vn) {
    return vn.description == null &&
        vn.tags.isEmpty &&
        vn.developers.isEmpty &&
        vn.screenshots.isEmpty &&
        vn.platforms.isEmpty;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (_isVnIncomplete(vn)) {
      final provider = vnDetailProvider(vn.id);
      final detailAsync = ref.watch(provider);

      return detailAsync.when(
        data: (fullVn) => VnDetailContent(vn: fullVn),
        loading: () => Scaffold(
          backgroundColor: context.appBackground,
          appBar: AppBar(
            backgroundColor: context.appBackground,
            elevation: 0,
            leading: const AppBackButton(),
          ),
          body: Center(
            child: CircularProgressIndicator(
              color: context.appAccentTeal,
            ),
          ),
        ),
        error: (error, stack) => Scaffold(
          backgroundColor: context.appBackground,
          appBar: AppBar(
            title: Text(ref.watch(titlePreferenceProvider).forNovel(vn)),
            backgroundColor: context.appBackground,
            elevation: 0,
            leading: const AppBackButton(),
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: DetailSectionStatus.error(
                message: 'Could not load visual novel details.',
                onRetry: () => ref.invalidate(provider),
              ),
            ),
          ),
        ),
      );
    }

    return VnDetailContent(vn: vn);
  }
}
