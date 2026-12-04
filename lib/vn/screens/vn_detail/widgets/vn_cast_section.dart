import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/characters_section.dart';

class VnCastSection extends ConsumerWidget {
  const VnCastSection({super.key, required this.vnId});

  final String vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = novelCastProvider(vnId);

    return ref
        .watch(provider)
        .when(
          skipLoadingOnReload: false,
          data: (characters) => characters.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: CharactersSection(characters: characters, vnId: vnId),
                ),
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: LinearProgressIndicator(),
          ),
          error: (_, _) => TextButton(
            onPressed: () => ref.invalidate(provider),
            child: const Text('Retry characters'),
          ),
        );
  }
}
