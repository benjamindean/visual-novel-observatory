import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/vn_tag.dart';
import '../utils/vndb_safe_content_filter.dart';
import '../../core/storage/app_storage.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

typedef VnFilterSelection = ({VnFilterState filters, VnSortState sort});

class VnFilterState {
  final List<String> lang;
  final List<String> platform;
  final List<int> length;
  final List<int> devStatus;
  final double minRating; // 0.0 to 10.0
  final int minVotes;
  final String? releasedFrom;
  final String? releasedTo;
  final List<VnTag> tags;
  final List<String> originalLanguages;
  final List<VnTag> excludedTags;
  final List<String> releaseTypes;
  final bool matchSameRelease;

  const VnFilterState({
    this.lang = const [],
    this.platform = const [],
    this.length = const [],
    this.devStatus = const [],
    this.minRating = 7.0,
    this.minVotes = 50,
    this.releasedFrom,
    this.releasedTo,
    this.tags = const [],
    this.originalLanguages = const [],
    this.excludedTags = const [],
    this.releaseTypes = const [],
    this.matchSameRelease = false,
  });

  VnFilterState copyWith({
    List<String>? lang,
    List<String>? platform,
    List<int>? length,
    List<int>? devStatus,
    double? minRating,
    int? minVotes,
    String? Function()? releasedFrom,
    String? Function()? releasedTo,
    List<VnTag>? tags,
    List<String>? originalLanguages,
    List<VnTag>? excludedTags,
    List<String>? releaseTypes,
    bool? matchSameRelease,
  }) {
    return VnFilterState(
      lang: lang ?? this.lang,
      platform: platform ?? this.platform,
      length: length ?? this.length,
      devStatus: devStatus ?? this.devStatus,
      minRating: minRating ?? this.minRating,
      minVotes: minVotes ?? this.minVotes,
      releasedFrom: releasedFrom != null ? releasedFrom() : this.releasedFrom,
      releasedTo: releasedTo != null ? releasedTo() : this.releasedTo,
      tags: tags ?? this.tags,
      originalLanguages: originalLanguages ?? this.originalLanguages,
      excludedTags: excludedTags ?? this.excludedTags,
      releaseTypes: releaseTypes ?? this.releaseTypes,
      matchSameRelease: matchSameRelease ?? this.matchSameRelease,
    );
  }

  VnFilterState selectTags(List<VnTag> selected, {required bool exclude}) {
    final ids = selected.map((tag) => tag.id).toSet();
    final other = exclude ? tags : excludedTags;
    final remaining = other.where((tag) => !ids.contains(tag.id)).toList();

    return copyWith(
      tags: exclude ? remaining : selected,
      excludedTags: exclude ? selected : remaining,
    );
  }

  bool get isEmpty =>
      lang.isEmpty &&
      platform.isEmpty &&
      length.isEmpty &&
      devStatus.isEmpty &&
      minRating == 7.0 &&
      minVotes == 50 &&
      releasedFrom == null &&
      releasedTo == null &&
      tags.isEmpty &&
      originalLanguages.isEmpty &&
      excludedTags.isEmpty &&
      releaseTypes.isEmpty &&
      !matchSameRelease;

  Map<String, dynamic> toJson() {
    return {
      'lang': lang,
      'platform': platform,
      'length': length,
      'devStatus': devStatus,
      'minRating': minRating,
      'minVotes': minVotes,
      'releasedFrom': releasedFrom,
      'releasedTo': releasedTo,
      'originalLanguages': originalLanguages,
      'excludedTags': excludedTags.map((tag) => tag.toJson()).toList(),
      'releaseTypes': releaseTypes,
      'matchSameRelease': matchSameRelease,
      'tags': tags
          .map(
            (t) => t.toJson(),
          )
          .toList(),
    };
  }

  factory VnFilterState.fromJson(Map<String, dynamic> json) {
    return VnFilterState(
      lang: List<String>.from(json['lang'] ?? const []),
      platform: List<String>.from(json['platform'] ?? const []),
      length: List<int>.from(json['length'] ?? const []),
      devStatus: List<int>.from(json['devStatus'] ?? const []),
      minRating: (json['minRating'] as num?)?.toDouble() ?? 7.0,
      minVotes: json['minVotes'] as int? ?? 50,
      releasedFrom: json['releasedFrom'] as String?,
      releasedTo: json['releasedTo'] as String?,
      originalLanguages: List<String>.from(json['originalLanguages'] ?? []),
      excludedTags:
          (json['excludedTags'] as List?)
              ?.map(
                (tag) => VnTag.fromJson(Map<String, dynamic>.from(tag as Map)),
              )
              .toList() ??
          const [],
      releaseTypes: List<String>.from(json['releaseTypes'] ?? []),
      matchSameRelease: json['matchSameRelease'] == true,
      tags:
          (json['tags'] as List?)
              ?.map(
                (t) => VnTag.fromJson(
                  Map<String, dynamic>.from(t),
                ),
              )
              .toList() ??
          const [],
    );
  }

  List<dynamic> buildQuery({
    String query = '',
    required int spoilerLevel,
    required bool hideSexualContent,
  }) {
    final term = query.trim();

    return combineVndbFilters([
      if (term.isNotEmpty) ['search', '=', term],
      ...buildApiFilters(
        spoilerLevel: spoilerLevel,
        hideSexualContent: hideSexualContent,
      ),
    ]);
  }

  List<dynamic> buildApiFilters({
    int spoilerLevel = 0,
    bool hideSexualContent = false,
  }) {
    final tagSpoilerLevel = _normalizedSpoilerLevel(spoilerLevel);
    final releaseFilters = [
      if (matchSameRelease && lang.isNotEmpty) _oneOf('lang', lang),
      if (matchSameRelease && platform.isNotEmpty) _oneOf('platform', platform),
      if (releaseTypes.isNotEmpty) _oneOf('rtype', releaseTypes),
    ];

    return [
      if (releaseFilters.isNotEmpty)
        ['release', '=', combineVndbFilters(releaseFilters)],
      if (originalLanguages.isNotEmpty) _oneOf('olang', originalLanguages),
      if (!matchSameRelease && lang.isNotEmpty) _oneOf('lang', lang),
      if (!matchSameRelease && platform.isNotEmpty)
        _oneOf('platform', platform),
      if (length.isNotEmpty) _oneOf('length', length),
      if (devStatus.isNotEmpty) _oneOf('devstatus', devStatus),
      if (minRating > 0)
        ['rating', '>=', (minRating * 10).round().clamp(10, 100)],
      if (minVotes > 0) ['votecount', '>=', minVotes],
      if (releasedFrom != null) ['released', '>=', releasedFrom],
      if (releasedTo != null) ['released', '<=', releasedTo],
      for (final tag in tags)
        if (!hideSexualContent || tag.category != 'ero')
          [
            'tag',
            '=',
            [tag.id, tagSpoilerLevel, 0],
          ],
      for (final tag in excludedTags)
        if (!hideSexualContent || tag.category != 'ero')
          [
            'tag',
            '!=',
            [tag.id, tagSpoilerLevel, 0],
          ],
    ];
  }

  List<dynamic> _oneOf(String field, List<Object> values) => values.length == 1
      ? [field, '=', values.single]
      : [
          'or',
          for (final value in values) [field, '=', value],
        ];

  int _normalizedSpoilerLevel(int spoilerLevel) {
    if (spoilerLevel < 0) {
      return 0;
    }

    if (spoilerLevel > 2) {
      return 2;
    }

    return spoilerLevel;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is VnFilterState &&
        listEquals(other.lang, lang) &&
        listEquals(other.platform, platform) &&
        listEquals(other.length, length) &&
        listEquals(other.devStatus, devStatus) &&
        other.minRating == minRating &&
        other.minVotes == minVotes &&
        other.releasedFrom == releasedFrom &&
        other.releasedTo == releasedTo &&
        listEquals(other.tags, tags) &&
        listEquals(other.originalLanguages, originalLanguages) &&
        listEquals(other.excludedTags, excludedTags) &&
        listEquals(other.releaseTypes, releaseTypes) &&
        other.matchSameRelease == matchSameRelease;
  }

  @override
  int get hashCode {
    return Object.hash(
      Object.hashAll(lang),
      Object.hashAll(platform),
      Object.hashAll(length),
      Object.hashAll(devStatus),
      minRating,
      minVotes,
      releasedFrom,
      releasedTo,
      Object.hashAll(tags),
      Object.hashAll(originalLanguages),
      Object.hashAll(excludedTags),
      Object.hashAll(releaseTypes),
      matchSameRelease,
    );
  }
}

class VnFilterNotifier extends Notifier<VnFilterState> {
  static const String _filterKey = 'user_vn_filters';

  @override
  VnFilterState build() {
    final box = AppStorage.mainBox;
    final savedFilterMap = box.get(_filterKey);

    if (savedFilterMap != null) {
      try {
        final Map<String, dynamic> json = Map<String, dynamic>.from(
          savedFilterMap as Map,
        );

        return VnFilterState.fromJson(json);
      } catch (e) {
        // Fallback on error
      }
    }

    return VnFilterState();
  }

  Future<void> update(VnFilterState value) async {
    state = value;
    final box = AppStorage.mainBox;

    await box.put(_filterKey, value.toJson());
  }
}

final vnFilterProvider = NotifierProvider<VnFilterNotifier, VnFilterState>(
  VnFilterNotifier.new,
);

final hasActiveHomeFiltersProvider = Provider<bool>((ref) {
  final filters = ref.watch(vnFilterProvider);

  return !filters.isEmpty;
});

class VnSortState {
  static const relevance = VnSortState(field: 'searchrank', descending: false);

  final String field;
  final bool descending;

  const VnSortState({
    required this.field,
    this.descending = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'field': field,
      'descending': descending,
    };
  }

  factory VnSortState.fromJson(Map<String, dynamic> json) {
    return VnSortState(
      field: json['field'] as String? ?? 'rating',
      descending: json['descending'] as bool? ?? true,
    );
  }

  VnSortState copyWith({
    String? field,
    bool? descending,
  }) {
    return VnSortState(
      field: field ?? this.field,
      descending: descending ?? this.descending,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is VnSortState &&
        other.field == field &&
        other.descending == descending;
  }

  @override
  int get hashCode => Object.hash(field, descending);
}

class VnSortNotifier extends Notifier<VnSortState> {
  static const String _sortKey = 'user_vn_sort';

  @override
  VnSortState build() {
    final box = AppStorage.mainBox;
    final savedSortMap = box.get(_sortKey);

    if (savedSortMap != null) {
      try {
        final Map<String, dynamic> json = Map<String, dynamic>.from(
          savedSortMap as Map,
        );

        return VnSortState.fromJson(json);
      } catch (e) {
        // Fallback on error
      }
    }

    return const VnSortState(
      field: 'rating',
      descending: true,
    );
  }

  Future<void> _saveSort(VnSortState sortState) async {
    final box = AppStorage.mainBox;

    await box.put(_sortKey, sortState.toJson());
  }

  void updateField(String field) {
    final bool defaultDesc = field != 'title' && field != 'id';

    state = VnSortState(
      field: field,
      descending: defaultDesc,
    );
    _saveSort(state);
  }

  void toggleDirection() {
    state = state.copyWith(
      descending: !state.descending,
    );
    _saveSort(state);
  }

  void updateSort({
    required String field,
    required bool descending,
  }) {
    state = VnSortState(
      field: field,
      descending: descending,
    );
    _saveSort(state);
  }
}

final vnSortProvider = NotifierProvider<VnSortNotifier, VnSortState>(
  VnSortNotifier.new,
);
