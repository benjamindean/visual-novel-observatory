import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../models/vn_voice_actor.dart';
import '../../providers/vn_providers.dart';
import '../../widgets/detail_app_bar.dart';
import '../../widgets/return_to_vn_button.dart';
import 'widgets/character_detail_content.dart';

class CharacterScreen extends ConsumerWidget {
  const CharacterScreen({super.key, required this.association, this.vnId});

  final VnVoiceActorAssociation association;
  final String? vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preview = association.character;
    final title = ref.watch(
      vnCharacterProvider(preview.id).select(
        (result) => result.value?.name ?? preview.name,
      ),
    );

    return Scaffold(
      backgroundColor: context.appBackground,
      floatingActionButton: const ReturnToVnButton(),
      appBar: DetailAppBar(title: title, subtitle: 'Character'),
      body: SafeArea(
        top: false,
        bottom: false,
        child: CharacterDetailContent(
          preview: preview,
          staff: association.staff,
          vnId: vnId,
        ),
      ),
    );
  }
}
