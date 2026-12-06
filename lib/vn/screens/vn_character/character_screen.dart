import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../models/vn_voice_actor.dart';
import '../../providers/vn_providers.dart';
import '../../widgets/detail_section_status.dart';
import '../../widgets/return_to_vn_button.dart';
import 'widgets/character_detail_content.dart';

class CharacterScreen extends ConsumerWidget {
  const CharacterScreen({super.key, required this.association, this.vnId});

  final VnVoiceActorAssociation association;
  final String? vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = vnCharacterProvider(association.character.id);
    final character = ref.watch(provider);

    return Scaffold(
      backgroundColor: context.appBackground,
      floatingActionButton: const ReturnToVnButton(),
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          character.value?.name ?? association.character.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: context.appBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: character.when(
          data: (data) => CharacterDetailContent(
            character: data,
            staff: association.staff,
            vnId: vnId,
          ),
          loading: () => Center(
            child: CircularProgressIndicator(
              color: context.appAccentTeal,
              semanticsLabel: 'Loading character',
            ),
          ),
          error: (_, _) => Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DetailSectionStatus.error(
                message: 'Could not load character.',
                onRetry: () => ref.invalidate(provider),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
