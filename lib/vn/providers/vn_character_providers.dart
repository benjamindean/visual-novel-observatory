import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/vn_character.dart';
import 'vn_core_providers.dart';

final vnCharacterProvider = FutureProvider.autoDispose
    .family<VnCharacter, String>((
      ref,
      characterId,
    ) async {
      final repository = ref.watch(publicVnRepositoryProvider);
      final character = await repository.getCharacterDetails(characterId);

      retainVnResult(ref);
      return character;
    });
