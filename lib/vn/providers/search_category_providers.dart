import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/app_storage.dart';
import '../models/vndb_catalog.dart';
import 'vndb_discovery_providers.dart';

enum SearchCategory {
  novels('visual novels'),
  characters('characters', CatalogKind.character),
  traits('traits', CatalogKind.trait),
  tags('tags', CatalogKind.tag),
  staff('staff', CatalogKind.staff),
  producers('producers', CatalogKind.producer);

  const SearchCategory(this.label, [this.kind]);

  final String label;
  final CatalogKind? kind;

  String get placeholder =>
      this == novels ? 'Search novels' : 'Search for $label';
}

class SearchCategoryNotifier extends Notifier<SearchCategory> {
  @override
  SearchCategory build() => SearchCategory.novels;

  void select(SearchCategory category) => state = category;
}

final searchCategoryProvider =
    NotifierProvider<SearchCategoryNotifier, SearchCategory>(
      SearchCategoryNotifier.new,
    );

class CatalogSearchRecents extends Notifier<List<CatalogEntry>> {
  CatalogSearchRecents(this.kind);

  final CatalogKind kind;

  @override
  List<CatalogEntry> build() {
    final key = _key(ref.watch(discoverySettingsProvider));

    try {
      final stored = AppStorage.mainBox.get(key) as String?;

      if (stored != null) {
        return (jsonDecode(stored) as List)
            .cast<Map<String, dynamic>>()
            .map(CatalogEntry.fromJson)
            .toList();
      }
    } catch (error, stackTrace) {
      developer.log(
        'Could not load recent catalog items.',
        error: error,
        stackTrace: stackTrace,
      );
    }

    return const [];
  }

  String _key(
    ({
      bool blurSexualContent,
      bool disableExplicitContent,
      int spoilerLevel,
    })
    settings,
  ) {
    return 'catalog_recents_${kind.name}_${settings.disableExplicitContent}'
        '_${settings.blurSexualContent}_${settings.spoilerLevel}';
  }

  Future<void> add(CatalogEntry entry) async {
    final key = _key(ref.read(discoverySettingsProvider));
    final entries = [
      entry,
      ...state.where((old) => old.id != entry.id).take(19),
    ];

    state = entries;
    try {
      await AppStorage.mainBox.put(
        key,
        jsonEncode(entries.map((entry) => entry.toJson()).toList()),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Could not save recent catalog items.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> clear() async {
    final key = _key(ref.read(discoverySettingsProvider));

    state = const [];

    try {
      await AppStorage.mainBox.delete(key);
    } catch (error, stackTrace) {
      developer.log(
        'Could not clear recent catalog items.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

final catalogSearchRecentsProvider =
    NotifierProvider.family<
      CatalogSearchRecents,
      List<CatalogEntry>,
      CatalogKind
    >(
      CatalogSearchRecents.new,
    );
