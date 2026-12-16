import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/vn_character.dart';
import '../../../models/vn_staff.dart';
import '../../../providers/vn_character_providers.dart';
import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/detail_section_status.dart';
import '../../../widgets/return_to_vn_button.dart';
import '../../../widgets/vn_retained_section.dart';
import 'character_about_section.dart';
import 'character_appearances.dart';
import 'character_header_section.dart';
import 'character_traits_section.dart';
import 'character_voice_actors.dart';

class CharacterDetailContent extends ConsumerStatefulWidget {
  const CharacterDetailContent({
    super.key,
    required this.preview,
    required this.staff,
    required this.vnId,
  });

  final VnCharacter preview;
  final VnStaff? staff;
  final String? vnId;

  @override
  ConsumerState<CharacterDetailContent> createState() =>
      CharacterDetailContentState();
}

class CharacterDetailContentState
    extends ConsumerState<CharacterDetailContent> {
  Animation<double>? _transition;
  bool _deferRelated = false;

  // Checking existence avoids starting new requests during the route animation.
  bool get _hasCachedSections {
    final vnId = widget.vnId;
    final appearances = visibleCharacterAppearancesProvider(
      (widget.preview.id, vnId),
    );

    return ref.read(appearances.exists) &&
        (vnId == null || ref.read(novelCreditsProvider(vnId).exists));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    final animation = route?.animation;

    if (animation == _transition) {
      return;
    }

    _transition?.removeStatusListener(_onStatus);
    _transition = animation;
    // Flutter reports a completed animation during the offstage hero layout.
    _deferRelated =
        route != null &&
        animation != null &&
        (route.offstage || !animation.isCompleted) &&
        !_hasCachedSections;

    if (_deferRelated) {
      animation?.addStatusListener(_onStatus);
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _transition?.removeStatusListener(_onStatus);
      setState(() => _deferRelated = false);
    }
  }

  @override
  void dispose() {
    _transition?.removeStatusListener(_onStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = vnCharacterProvider(widget.preview.id);
    final details = ref.watch(provider);
    final character = details.value ?? widget.preview;
    final description = character.description?.trim() ?? '';
    final showRelated = !_deferRelated && details.hasValue;

    final sections = SliverMainAxisGroup(
      slivers: [
        SliverList.list(
          children: [
            CharacterHeaderSection(
              character: character,
              vnId: widget.vnId,
              staff: widget.staff,
            ),
            if (!details.hasValue)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: details.hasError && !details.isLoading
                    ? DetailSectionStatus.error(
                        message: 'Could not load character.',
                        onRetry: () => ref.invalidate(provider),
                      )
                    : const DetailSectionStatus.loading(
                        message: 'Loading character',
                      ),
              )
            else if (description.isNotEmpty)
              VnRetainedSection(
                child: Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: CharacterAboutSection(description: description),
                ),
              ),
            if (showRelated) ...[
              if (widget.vnId case final String id)
                VnRetainedSection(
                  child: CharacterVoiceActors(
                    vnId: id,
                    characterId: character.id,
                  ),
                ),
              if (character.traits.isNotEmpty)
                VnRetainedSection(
                  child: CharacterTraitsSection(traits: character.traits),
                ),
            ],
          ],
        ),
        if (showRelated)
          CharacterAppearances(
            characterId: character.id,
            currentVnId: widget.vnId,
          ),
      ],
    );

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            ReturnToVnButton.contentPaddingOf(context),
          ),
          sliver: sections,
        ),
      ],
    );
  }
}
