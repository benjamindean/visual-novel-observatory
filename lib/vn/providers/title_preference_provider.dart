import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/providers/settings_provider.dart';
import '../models/visual_novel.dart';

typedef TitlePreference = ({String language, bool romanized});

final titlePreferenceProvider = Provider<TitlePreference>((ref) {
  return ref.watch(
    settingsProvider.select(
      (settings) => (
        language: settings.titleLanguage,
        romanized: settings.romanizeTitles,
      ),
    ),
  );
});

extension PreferredTitle on TitlePreference {
  String forNovel(VisualNovel vn) => resolve(vn.title, vn.titles);

  String resolve(String fallback, List<VnTitle> titles) {
    final preferred =
        titles.where((title) => title.lang == language).firstOrNull ??
        titles.where((title) => title.main).firstOrNull;

    if (preferred == null) {
      return fallback;
    }

    final latin = preferred.latin;

    return romanized && latin != null && latin.isNotEmpty
        ? latin
        : preferred.title;
  }
}
