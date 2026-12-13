import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../settings/providers/settings_provider.dart';
import '../../../models/vn_tag.dart';
import '../../../models/vndb_catalog.dart';
import '../../../providers/vndb_discovery_providers.dart';

class TagHomeFilterButton extends ConsumerWidget {
  const TagHomeFilterButton({super.key, required this.tag});

  final VnTag tag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blurSexual = ref.watch(
      settingsProvider.select((settings) => settings.blurSexualContent),
    );
    final category =
        tag.category ??
        ref
            .watch(catalogProfileProvider((kind: CatalogKind.tag, id: tag.id)))
            .value
            ?.category;

    if (blurSexual && (category == null || category == 'ero')) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton.icon(
          onPressed: () => context.push(
            '/home/create-filter',
            extra: tag.copyWith(category: category),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Create Home Tab'),
          style: FilledButton.styleFrom(
            shape: const StadiumBorder(),
            minimumSize: const Size(0, 34),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            textStyle: Theme.of(context).textTheme.labelMedium,
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
      ),
    );
  }
}
