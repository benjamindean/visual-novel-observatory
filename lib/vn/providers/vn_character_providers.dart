import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/vn_character.dart';
import 'vn_core_providers.dart';

final vnCharacterProvider = FutureProvider.family<VnCharacter, String>((
  ref,
  characterId,
) {
  final repository = ref.watch(publicVnRepositoryProvider);

  return retryOnRevisit(ref, repository.getCharacterDetails(characterId));
});
