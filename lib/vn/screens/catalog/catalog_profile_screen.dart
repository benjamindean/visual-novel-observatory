import '../../../core/widgets/app_back_button.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../providers/vndb_discovery_providers.dart';
import 'widgets/catalog_page_view.dart';
import 'widgets/catalog_profile_content.dart';

class CatalogProfileScreen extends ConsumerWidget {
  const CatalogProfileScreen({super.key, required this.target});

  final CatalogProfileId target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = catalogProfileProvider(target);
    final profile = ref.watch(provider);
    final entry = profile.asData?.value;

    return Scaffold(
      backgroundColor: context.appBackground,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(entry?.name ?? target.kind.label),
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
              ? const Center(child: Text('Entry unavailable.'))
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
