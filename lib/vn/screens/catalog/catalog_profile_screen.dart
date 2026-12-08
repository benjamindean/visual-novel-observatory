import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_back_button.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../providers/vndb_discovery_providers.dart';
import '../../widgets/return_to_vn_button.dart';
import 'widgets/catalog_page_view.dart';
import 'widgets/catalog_profile_content.dart';

class VoiceActorProfileTarget {
  const VoiceActorProfileTarget(this.id);

  final String id;
}

class CatalogProfileScreen extends ConsumerWidget {
  const CatalogProfileScreen({
    super.key,
    required this.target,
    this.isVoiceActor = false,
  });

  final CatalogProfileId target;
  final bool isVoiceActor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = catalogProfileProvider(target);
    final profile = ref.watch(provider);
    final entry = profile.asData?.value;

    return Scaffold(
      backgroundColor: context.appBackground,
      floatingActionButton: const ReturnToVnButton(),
      appBar: AppBar(
        leading: const AppBackButton(),
        centerTitle: isVoiceActor ? true : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            if (isVoiceActor)
              Tooltip(
                message: 'Voice actor',
                child: SizedBox.square(
                  dimension: 24,
                  child: Center(
                    child: Icon(
                      Icons.mic_none_rounded,
                      size: 20,
                      color: context.appAccentTeal,
                    ),
                  ),
                ),
              ),
            Flexible(
              child: Text(
                entry?.name ?? target.kind.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: context.appBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: profile.when(
          skipLoadingOnReload: false,
          data: (entry) => entry == null
              ? const AppEmptyState(
                  icon: Icons.search_off_rounded,
                  message: 'Entry unavailable.',
                )
              : CatalogProfileContent(target: target, entry: entry),
          loading: () => Center(
            child: CircularProgressIndicator(
              color: context.appAccentTeal,
              semanticsLabel: 'Loading profile',
            ),
          ),
          error: (error, _) => CatalogLoadError(
            error: error,
            onRetry: () => ref.invalidate(provider),
          ),
        ),
      ),
    );
  }
}
