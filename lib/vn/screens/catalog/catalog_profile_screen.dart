import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../theme/app_theme.dart';
import '../../models/vndb_catalog.dart';
import '../../providers/vndb_discovery_providers.dart';
import '../../widgets/detail_app_bar.dart';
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
    this.developerName,
  });

  final CatalogProfileId target;
  final bool isVoiceActor;
  final String? developerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = catalogProfileProvider(target);
    final profile = ref.watch(provider);
    final name = profile.asData?.value?.name ?? developerName;
    final subtitle = switch (target.kind) {
      CatalogKind.character => 'Character',
      CatalogKind.tag => 'Tag',
      CatalogKind.trait => 'Trait',
      CatalogKind.staff => isVoiceActor ? 'Voice actor' : 'Staff',
      CatalogKind.producer => developerName != null ? 'Developer' : 'Producer',
    };

    return Scaffold(
      backgroundColor: context.appBackground,
      floatingActionButton: const ReturnToVnButton(),
      appBar: DetailAppBar(
        title: name ?? target.kind.label,
        subtitle: name == null ? null : subtitle,
        titleIcon: isVoiceActor
            ? Tooltip(
                message: 'Voice actor',
                child: Icon(
                  Icons.mic_none_rounded,
                  size: 20,
                  color: context.appAccentTeal,
                ),
              )
            : null,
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
