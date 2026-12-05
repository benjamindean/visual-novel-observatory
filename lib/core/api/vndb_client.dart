import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../vn/models/visual_novel.dart';
import '../../vn/models/vn_character.dart';
import '../../vn/models/vndb_catalog.dart';
import '../../vn/utils/vndb_character_name.dart';
import '../../vn/utils/vndb_safe_content_filter.dart';
import 'vndb_cache_interceptor.dart';
import 'vndb_read_cache.dart';

part 'vndb_discovery_client.dart';

class VndbClient {
  static const String _baseUrl = 'https://api.vndb.org/kana';
  final Dio _dio;
  final VndbReadCache? _readCache;

  VndbClient({
    Dio? dio,
    String? token,
    VndbReadCache? readCache,
    void Function()? onConnectionFailure,
  }) : _readCache = token == null ? readCache : null,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 10),
               receiveTimeout: const Duration(seconds: 25),
             ),
           ) {
    _dio.options.baseUrl = _baseUrl;
    _dio.options.headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };

    _dio.interceptors.add(
      VndbCacheInterceptor(
        cache: _readCache,
        onConnectionFailure: onConnectionFailure,
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          debugPrint('--> ${options.method} ${options.uri}');

          return handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint(
            '<-- [${response.statusCode}] ${response.requestOptions.method} ${response.requestOptions.uri}',
          );

          return handler.next(response);
        },
        onError: (dioError, handler) {
          debugPrint(
            '<-- ERROR: ${dioError.message} for ${dioError.requestOptions.method} ${dioError.requestOptions.uri}',
          );

          return handler.next(dioError);
        },
      ),
    );
  }

  // VN fields for list queries and detail screens.
  static const String _vnFields =
      'title,alttitle,titles{lang,title,latin,official,main},aliases,description,average,rating,votecount,released,olang,devstatus,platforms,languages,length,length_minutes,length_votes,'
      'image{url,dims,thumbnail,sexual,violence},'
      'extlinks{id,name,label,url},'
      'developers{id,name,original},'
      'tags{id,name,spoiler,rating,category},'
      'screenshots{url,dims,thumbnail,sexual,violence},'
      'relations{id,relation,relation_official,title,alttitle,image{url,dims,sexual,violence},rating}';

  static const String _characterFields =
      'name,original,description,image{url,dims,sexual,violence},gender,blood_type,birthday,height,weight,bust,waist,hips,cup,age,vns{id,title,role,spoiler},traits{id,name,group_name,sexual,spoiler}';

  /// Helper to send generic POST query to VNDB /vn endpoint
  Future<Map<String, dynamic>> _postVnQuery(
    Map<String, dynamic> body, {
    Options? options,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/vn',
        data: body,
        options: options,
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data!;
      } else {
        throw Exception(
          'Failed to query VNDB API: Code ${response.statusCode}\nBody: ${response.data}',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        'Failed to query VNDB API: ${e.message}\nBody: ${e.response?.data}',
      );
    }
  }

  Future<Map<String, dynamic>> _postReleaseQuery(
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/release',
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data!;
      } else {
        throw Exception(
          'Failed to query VNDB API: Code ${response.statusCode}\nBody: ${response.data}',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        'Failed to query VNDB API: ${e.message}\nBody: ${e.response?.data}',
      );
    }
  }

  Future<Map<String, dynamic>> _postCharacterQuery(
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/character',
        data: body,
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data!;
      } else {
        throw Exception(
          'Failed to query VNDB API: Code ${response.statusCode}\nBody: ${response.data}',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        'Failed to query VNDB API: ${e.message}\nBody: ${e.response?.data}',
      );
    }
  }

  /// Validate a token using the authinfo endpoint
  Future<Map<String, dynamic>> validateToken(String token) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/authinfo',
        options: Options(headers: {'Authorization': 'Token $token'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data!;
      } else {
        throw Exception(
          'Invalid API token or connection error. Code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw Exception('Invalid API token or connection error: ${e.message}');
    }
  }

  Future<VisualNovel> getVisualNovelDetails(
    String vnId, {
    bool disableExplicitContentFilter = false,
  }) async {
    final body = {
      'filters': applyVndbSafeContentFilters(
        filters: [
          'id',
          '=',
          vnId,
        ],
        disableExplicitContent: disableExplicitContentFilter,
      ),
      'fields': _vnFields,
      'results': 1,
    };
    final data = await _postVnQuery(body);
    final results = data['results'] as List? ?? [];

    if (results.isEmpty) {
      throw Exception('Visual novel not found');
    }

    return VisualNovel.fromJson(results.first as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getCharacterDetails(String characterId) async {
    final body = {
      'filters': ['id', '=', characterId],
      'fields': _characterFields,
      'results': 1,
    };
    final data = await _postCharacterQuery(body);
    final results = data['results'] as List? ?? [];

    if (results.isEmpty) {
      throw Exception('Character not found');
    }

    return results.first as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getReleases(String vnId) async {
    final body = {
      'filters': [
        'vn',
        '=',
        ['id', '=', vnId],
      ],
      'fields': 'title,alttitle,released,platforms,languages{lang,title,latin,mtl,main},vns{id,title,rtype},minage,patch,freeware,uncensored,official',
      'sort': 'released',
      'reverse': true,
      'results': 100,
    };

    final data = await _postReleaseQuery(body);
    final results = data['results'] as List? ?? [];

    return results.map((e) => e as Map<String, dynamic>).toList();
  }

  /// Search visual novels by text query
  Future<Map<String, dynamic>> searchVisualNovels({
    required String query,
    required int page,
    int resultsPerPage = 15,
    bool disableExplicitContentFilter = false,
  }) async {
    final body = {
      'filters': applyVndbSafeContentFilters(
        filters: ['search', '=', query],
        disableExplicitContent: disableExplicitContentFilter,
      ),
      'fields': _vnFields,
      'sort': 'searchrank',
      'reverse': false,
      'results': resultsPerPage,
      'page': page,
      'count': true,
    };

    final data = await _postVnQuery(body);

    final results = data['results'] as List? ?? [];

    final vns = _parseVisualNovels(results);

    final hasMore = data['more'] as bool? ?? false;

    return {'vns': vns, 'hasMore': hasMore};
  }

  /// Get visual novels filtered by a tag ID (paginated)
  Future<Map<String, dynamic>> getVisualNovelsByTag({
    required String tagId,
    required int spoilerLevel,
    required int page,
    int resultsPerPage = 15,
    bool disableExplicitContentFilter = false,
  }) async {
    final body = {
      'filters': applyVndbSafeContentFilters(
        filters: [
          'tag',
          '=',
          [
            tagId,
            _normalizedTagSpoilerLevel(spoilerLevel),
            0,
          ],
        ],
        disableExplicitContent: disableExplicitContentFilter,
      ),
      'fields': _vnFields,
      'sort': 'rating',
      'reverse': true,
      'results': resultsPerPage,
      'page': page,
      'count': true,
    };

    final data = await _postVnQuery(body);

    final results = data['results'] as List? ?? [];

    final vns = _parseVisualNovels(results);

    final hasMore = data['more'] as bool? ?? false;

    return {'vns': vns, 'hasMore': hasMore};
  }

  Future<Map<String, dynamic>> getVisualNovelsByDeveloper({
    required String developerId,
    required int page,
    int resultsPerPage = 15,
    bool disableExplicitContentFilter = false,
  }) async {
    final body = {
      'filters': applyVndbSafeContentFilters(
        filters: [
          'developer',
          '=',
          [
            'id',
            '=',
            developerId,
          ],
        ],
        disableExplicitContent: disableExplicitContentFilter,
      ),
      'fields': _vnFields,
      'sort': 'rating',
      'reverse': true,
      'results': resultsPerPage,
      'page': page,
      'count': true,
    };

    final data = await _postVnQuery(body);

    final results = data['results'] as List? ?? [];

    final vns = _parseVisualNovels(results);

    final hasMore = data['more'] as bool? ?? false;

    return {'vns': vns, 'hasMore': hasMore};
  }

  int _normalizedTagSpoilerLevel(int spoilerLevel) {
    if (spoilerLevel < 0) {
      return 0;
    }

    if (spoilerLevel > 2) {
      return 2;
    }

    return spoilerLevel;
  }

  Future<Map<String, dynamic>> getVisualNovels({
    required List<dynamic> filters,
    required int page,
    int resultsPerPage = 22,
    String? sort,
    bool reverse = true,
    bool disableExplicitContentFilter = false,
    String? cacheKey,
    bool refresh = false,
  }) async {
    final body = {
      'filters': applyVndbSafeContentFilters(
        filters: filters,
        disableExplicitContent: disableExplicitContentFilter,
      ),
      'fields': _vnFields,
      'sort': sort,
      if (sort != null) 'reverse': reverse,
      'results': resultsPerPage,
      'page': page,
      'count': true,
    };

    final data = await _postVnQuery(
      body,
      options: Options(
        extra: {
          VndbCacheInterceptor.cacheKeyOption: ?cacheKey,
          if (refresh) VndbCacheInterceptor.refreshOption: true,
        },
      ),
    );
    final results = data['results'] as List? ?? [];
    final vns = _parseVisualNovels(results);

    final hasMore = data['more'] as bool? ?? false;

    return {'vns': vns, 'hasMore': hasMore};
  }

  List<VisualNovel> readCachedVisualNovels(String key) {
    final results = _readCache?.read(key)?.data['results'];
    if (results is! List) {
      return const [];
    }

    try {
      return _parseVisualNovels(results);
    } catch (error, stackTrace) {
      developer.log(
        'Could not load cached visual novels.',
        error: error,
        stackTrace: stackTrace,
      );

      return const [];
    }
  }

  Future<List<Map<String, dynamic>>> getUserListLabels() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/ulist_labels');

      if (response.statusCode == 200 && response.data != null) {
        final labels = response.data!['labels'] as List? ?? [];

        return labels
            .map((e) => e as Map<String, dynamic>)
            .where((e) => e['id'] != 7)
            .toList();
      } else {
        throw Exception(
          'Failed to get ulist labels: Code ${response.statusCode}\nBody: ${response.data}',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        'Failed to get ulist labels: ${e.message}\nBody: ${e.response?.data}',
      );
    }
  }

  List<VisualNovel> _parseVisualNovels(List<dynamic> results) {
    return results
        .map((e) => VisualNovel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateUserListEntry({
    required String vnId,
    int? vote,
    bool updateVote = false,
    List<int>? labels,
    bool updateLabels = false,
  }) async {
    final body = <String, dynamic>{};

    if (updateVote) {
      body['vote'] = vote;
    }

    if (updateLabels) {
      body['labels'] = labels ?? <int>[];
    }

    try {
      final response = await _dio.patch<dynamic>('/ulist/$vnId', data: body);

      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        throw Exception(
          'Failed to update ulist entry: Code ${response.statusCode}\nBody: ${response.data}',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        'Failed to update ulist entry: ${e.message}\nBody: ${e.response?.data}',
      );
    }
  }

  Future<Map<String, dynamic>> getUserList({
    required String user,
    required int page,
    int resultsPerPage = 100,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/ulist',
        data: {
          'user': user,
          'fields': 'id, added, vote, labels{id}, vn{$_vnFields}',
          'sort': 'added',
          'reverse': true,
          'results': resultsPerPage,
          'page': page,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data!;
      } else {
        throw Exception(
          'Failed to query ulist: Code ${response.statusCode}\nBody: ${response.data}',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        'Failed to query ulist: ${e.message}\nBody: ${e.response?.data}',
      );
    }
  }

  Future<Map<String, dynamic>> getTagsPage({
    required int page,
    int resultsPerPage = 100,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/tag',
        data: {
          'fields': 'id, name, description, category',
          'results': resultsPerPage,
          'page': page,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data!;
      } else {
        throw Exception(
          'Failed to query tags: Code ${response.statusCode}\nBody: ${response.data}',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        'Failed to query tags: ${e.message}\nBody: ${e.response?.data}',
      );
    }
  }
}
