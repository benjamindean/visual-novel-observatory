part of 'vndb_client.dart';

extension VndbDiscoveryClient on VndbClient {
  Future<CatalogPage<Map<String, dynamic>>> _catalogPage(
    String endpoint, {
    required String fields,
    List<dynamic> filters = const [],
    String sort = 'id',
    bool reverse = false,
    int page = 1,
    int results = 30,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/$endpoint',
      data: {
        'fields': fields,
        'filters': filters,
        'sort': sort,
        'reverse': reverse,
        'page': page,
        'results': results,
      },
    );
    final data = response.data;

    if (data == null) {
      throw StateError('VNDB returned an empty response.');
    }

    return (
      entries: (data['results'] as List<dynamic>).cast<Map<String, dynamic>>(),
      hasMore: data['more'] == true,
    );
  }

  Future<CatalogPage<CatalogEntry>> getCatalogEntries(
    CatalogKind kind, {
    String query = '',
    String? id,
    int page = 1,
    bool hideSexualContent = false,
  }) async {
    final filters = <List<dynamic>>[
      if (id != null) ['id', '=', id],
      if (query.isNotEmpty) ['search', '=', query],
      if (kind == CatalogKind.staff && query.isEmpty) ['ismain', '=', 1],
      if (kind == CatalogKind.tag && hideSexualContent)
        ['category', '!=', 'ero'],
    ];
    final fields = id == null
        ? switch (kind) {
            CatalogKind.character ||
            CatalogKind.staff ||
            CatalogKind.producer => 'name,original',
            CatalogKind.tag => 'name,category,vn_count',
            CatalogKind.trait => 'name,group_name,sexual,char_count',
          }
        : switch (kind) {
            CatalogKind.character => 'name,original,description',
            CatalogKind.trait =>
              'name,description,aliases,group_name,sexual,char_count',
            CatalogKind.tag => 'name,description,aliases,category,vn_count',
            CatalogKind.staff =>
              'name,original,lang,description,aliases{name,ismain},'
                  'extlinks{id,name,label,url}',
            CatalogKind.producer =>
              'name,original,lang,type,description,aliases,'
                  'extlinks{id,name,label,url}',
          };
    final response = await _catalogPage(
      kind.name,
      fields: fields,
      filters: _discoveryFilters(filters),
      sort: query.isEmpty ? 'name' : 'searchrank',
      page: page,
      results: id == null ? 30 : 1,
    );

    return (
      entries: response.entries
          .map(CatalogEntry.fromJson)
          .where((entry) => !hideSexualContent || !entry.sexual)
          .toList(),
      hasMore: response.hasMore,
    );
  }

  Future<CatalogPage<VnCharacter>> getCharacters({
    String query = '',
    String? vnId,
    String? traitId,
    String? staffId,
    required int spoilerLevel,
    required bool disableExplicitContent,
    int page = 1,
  }) async {
    final novelFilters = applyVndbSafeContentFilters(
      filters: vnId == null ? const [] : ['id', '=', vnId],
      disableExplicitContent: disableExplicitContent,
    );
    final filters = <List<dynamic>>[
      if (query.isNotEmpty) ['search', '=', query],
      if (novelFilters.isNotEmpty) ['vn', '=', novelFilters],
      if (traitId != null)
        [
          'trait',
          '=',
          [traitId, spoilerLevel],
        ],
      if (staffId != null)
        [
          'seiyuu',
          '=',
          ['id', '=', staffId],
        ],
    ];
    final response = await _catalogPage(
      'character',
      fields: 'name,original,image{url,sexual,violence},vns{id,role,spoiler}',
      filters: _discoveryFilters(filters),
      sort: query.isEmpty ? 'name' : 'searchrank',
      page: page,
      results: vnId == null ? 30 : 100,
    );

    return (
      entries: response.entries
          .map(VnCharacter.fromJson)
          .where((character) => hasNamedCharacter(character.name))
          .where(
            (character) => character.vns.any(
              (appearance) =>
                  (vnId == null || appearance.id == vnId) &&
                  (appearance.spoiler ?? 0) <= spoilerLevel,
            ),
          )
          .map(
            (character) => vnId == null
                ? character
                : character.copyWith(
                    vns: character.vns
                        .where(
                          (appearance) =>
                              appearance.id == vnId &&
                              (appearance.spoiler ?? 0) <= spoilerLevel,
                        )
                        .toList(),
                  ),
          )
          .toList(),
      hasMore: response.hasMore,
    );
  }

  Future<Set<String>> getSafeNovelIds(List<String> ids) async {
    final visibleIds = <String>{};

    for (var start = 0; start < ids.length; start += 75) {
      final batch = ids.skip(start).take(75).toList();
      final response = await _catalogPage(
        'vn',
        fields: '',
        filters: applyVndbSafeContentFilters(
          filters: [
            'or',
            for (final id in batch) ['id', '=', id],
          ],
          disableExplicitContent: true,
        ),
        results: batch.length,
      );

      visibleIds.addAll(response.entries.map((entry) => entry['id'] as String));
    }

    return visibleIds;
  }

  Future<VnCredits> getCredits(String vnId) async {
    final response = await _catalogPage(
      'vn',
      fields:
          'editions{eid,name,lang,official},'
          'staff{id,name,original,role,eid,note},'
          'va{character{id,name},staff{id,name,original},note}',
      filters: ['id', '=', vnId],
      results: 1,
    );

    return response.entries.isEmpty
        ? const VnCredits()
        : VnCredits.fromJson(response.entries.single);
  }

  Future<CatalogPage<VnQuote>> getQuotes(String vnId, int page) async {
    final response = await _catalogPage(
      'quote',
      fields: 'quote,score,character{id,name}',
      filters: [
        'vn',
        '=',
        ['id', '=', vnId],
      ],
      sort: 'score',
      reverse: true,
      page: page,
      results: 5,
    );

    return (
      entries: response.entries.map(VnQuote.fromJson).toList(),
      hasMore: response.hasMore,
    );
  }

  Future<VisualNovel> getRandomNovel({
    required bool disableExplicitContent,
  }) async {
    final topId =
        _randomIdCeilings[disableExplicitContent] ??
        await _getRandomIdCeiling(disableExplicitContent);
    final target = Random().nextInt(topId) + 1;
    final response = await _catalogPage(
      'vn',
      fields: 'title',
      filters: applyVndbSafeContentFilters(
        filters: ['id', '>=', 'v$target'],
        disableExplicitContent: disableExplicitContent,
      ),
      results: 1,
    );

    if (response.entries.isEmpty) {
      _randomIdCeilings.remove(disableExplicitContent);
      throw StateError('No matching visual novel found. Try again.');
    }

    return VisualNovel.fromJson(response.entries.single);
  }

  Future<int> _getRandomIdCeiling(bool disableExplicitContent) async {
    final response = await _catalogPage(
      'vn',
      fields: '',
      filters: applyVndbSafeContentFilters(
        filters: const [],
        disableExplicitContent: disableExplicitContent,
      ),
      reverse: true,
      results: 1,
    );

    if (response.entries.isEmpty) {
      throw StateError('No matching visual novel found.');
    }

    final id = response.entries.single['id'] as String;
    final number = int.parse(id.substring(1));

    _randomIdCeilings[disableExplicitContent] = number;
    return number;
  }
}

List<dynamic> _discoveryFilters(List<List<dynamic>> filters) =>
    switch (filters) {
      [] => const [],
      [final single] => single,
      _ => ['and', ...filters],
    };
