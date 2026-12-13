import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../../core/storage/app_storage.dart';
import '../models/vn_ulist_entry.dart';
import 'title_preference_provider.dart';
import 'vn_filter_providers.dart';

const librarySortFields = {
  'added': 'Date added',
  'title': 'Title',
  'vote': 'My Vote',
  'rating': 'VNDB rating',
};

final librarySortProvider = NotifierProvider<LibrarySortNotifier, VnSortState>(
  LibrarySortNotifier.new,
);

class LibrarySortNotifier extends Notifier<VnSortState> {
  String? _key;

  @override
  VnSortState build() {
    final id = ref.watch(authProvider.select((auth) => auth.value?.userId));

    _key = id == null ? null : 'library_sort_$id';
    final value = _key == null ? null : AppStorage.mainBox.get(_key);

    if (value is Map && librarySortFields.containsKey(value['field'])) {
      return VnSortState.fromJson(Map<String, dynamic>.from(value));
    }

    return const VnSortState(field: 'added');
  }

  Future<void> select(VnSortState sort) async {
    final key = _key;

    if (key == null) {
      return;
    }

    await AppStorage.mainBox.put(key, sort.toJson());

    if (ref.mounted && key == _key) {
      state = sort;
    }
  }
}

void sortLibraryEntries(
  List<VnUlistEntry> entries,
  VnSortState sort,
  TitlePreference? titles,
) {
  final names = titles == null
      ? null
      : {
          for (final entry in entries)
            entry.id: titles.forNovel(entry.vn!).toLowerCase(),
        };

  int compareScore(num? a, num? b) {
    // Unrated titles stay below scored titles in either direction.
    if (a == null) {
      return b == null ? 0 : 1;
    }
    if (b == null) {
      return -1;
    }

    return sort.descending ? b.compareTo(a) : a.compareTo(b);
  }

  entries.sort((a, b) {
    final result = switch (sort.field) {
      'title' =>
        sort.descending
            ? names![b.id]!.compareTo(names[a.id]!)
            : names![a.id]!.compareTo(names[b.id]!),
      'vote' => compareScore(a.vote, b.vote),
      'rating' => compareScore(a.vn!.rating, b.vn!.rating),
      _ => compareScore(a.added, b.added),
    };

    return result == 0 ? a.id.compareTo(b.id) : result;
  });
}
