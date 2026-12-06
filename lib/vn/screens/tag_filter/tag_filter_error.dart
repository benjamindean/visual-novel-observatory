import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/vn_tags_providers.dart';
import '../../widgets/detail_section_status.dart';

class TagFilterError extends ConsumerWidget {
  const TagFilterError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: DetailSectionStatus.error(
          message: message,
          onRetry: () =>
              ref.read(localTagsProvider.notifier).fetchAndCacheAllTags(),
        ),
      ),
    );
  }
}
