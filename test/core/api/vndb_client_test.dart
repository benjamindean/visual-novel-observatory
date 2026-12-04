import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visual_novel_observatory/core/api/vndb_client.dart';

void main() {
  late Dio dio;
  late RecordingHttpClientAdapter adapter;

  setUp(() {
    dio = Dio();
    adapter = RecordingHttpClientAdapter();
    dio.httpClientAdapter = adapter;
  });

  tearDown(() {
    dio.close(force: true);
  });

  test('configures the VNDB endpoint and token header', () {
    VndbClient(dio: dio, token: 'secret-token');

    expect(dio.options.baseUrl, 'https://api.vndb.org/kana');
    expect(dio.options.headers['Content-Type'], 'application/json');
    expect(dio.options.headers['Authorization'], 'Token secret-token');
  });

  test('search sends pagination and parses VNDB results', () async {
    adapter.enqueueJson({
      'results': [
        {
          'id': 'v17',
          'title': 'Ever17',
          'rating': 85,
          'image': {
            'url': 'https://example.test/cover.jpg',
            'dims': [600, 900],
            'sexual': 0.1,
            'violence': 0.2,
          },
        },
      ],
      'more': true,
    });
    final client = VndbClient(dio: dio);

    final result = await client.searchVisualNovels(
      query: 'Ever17',
      page: 3,
      resultsPerPage: 20,
    );

    final request = adapter.requests.single;
    final body = request.data as Map<String, dynamic>;
    final vns = result['vns'] as List;

    expect(request.path, '/vn');
    expect(body['filters'], ['search', '=', 'Ever17']);
    expect(body['page'], 3);
    expect(body['results'], 20);
    expect(body['count'], isTrue);
    expect(body['sort'], 'searchrank');
    expect(body['reverse'], isFalse);
    expect(result['hasMore'], isTrue);
    expect(vns.single.id, 'v17');
    expect(vns.single.rating, 8.5);
  });

  test('safe search applies request-level content predicates', () async {
    adapter.enqueueJson({'results': [], 'more': false});
    final client = VndbClient(dio: dio);

    await client.searchVisualNovels(
      query: 'test',
      page: 1,
      disableExplicitContentFilter: true,
    );

    final body = adapter.requests.single.data as Map<String, dynamic>;
    final filters = body['filters'] as List;

    expect(filters.first, 'and');
    expect(filters[1], ['search', '=', 'test']);
    expect(
      filters,
      contains(
        equals([
          'tag',
          '=',
          ['g235', 2, 0],
        ]),
      ),
    );
  });

  test(
    'character browsing omits placeholder names and keeps real names',
    () async {
      adapter.enqueueJson({
        'results': [
          for (final (id, name) in [
            ('c1', '???'),
            ('c2', 'Unknown'),
            ('c3', 'N/A'),
            ('c4', 'Na'),
            ('c5', '一ノ瀬'),
            ('c6', '2B'),
            ('c7', '？？？'),
          ])
            {
              'id': id,
              'name': name,
              'vns': [
                {'id': 'v17', 'role': 'side', 'spoiler': 0},
              ],
            },
        ],
        'more': true,
      });
      final client = VndbClient(dio: dio);

      final result = await client.getCharacters(
        spoilerLevel: 0,
        disableExplicitContent: false,
      );

      expect(result.entries.map((entry) => entry.id), ['c4', 'c5', 'c6']);
      expect(result.hasMore, isTrue);
    },
  );

  test(
    'cast includes unvoiced characters and checks the requested VN spoiler',
    () async {
      adapter.enqueueJson({
        'results': [
          {
            'id': 'c1',
            'name': 'Visible character',
            'vns': [
              {'id': 'v17', 'role': 'main', 'spoiler': 2},
              {'id': 'v17', 'role': 'side', 'spoiler': 0},
            ],
          },
          {
            'id': 'c2',
            'name': 'Hidden character',
            'vns': [
              {'id': 'v17', 'role': 'main', 'spoiler': 2},
              {'id': 'v2', 'role': 'side', 'spoiler': 0},
            ],
          },
        ],
        'more': true,
      });
      final client = VndbClient(dio: dio);

      final cast = await client.getCharacters(
        vnId: 'v17',
        spoilerLevel: 0,
        disableExplicitContent: false,
      );
      final request = adapter.requests.single;

      expect(request.path, '/character');
      expect(request.data['filters'], [
        'vn',
        '=',
        ['id', '=', 'v17'],
      ]);
      expect(cast.entries.single.id, 'c1');
      expect(cast.entries.single.roleForVn('v17'), 'side');
      expect(cast.hasMore, isTrue);
    },
  );

  test('credits decode edition, role, and actor associations', () async {
    adapter.enqueueJson({
      'results': [
        {
          'id': 'v17',
          'editions': [
            {'eid': 2, 'name': 'English', 'lang': 'en'},
          ],
          'staff': [
            {'id': 's1', 'name': 'Writer', 'role': 'scenario', 'eid': 2},
          ],
          'va': [
            {
              'staff': {'id': 's2', 'name': 'Actor'},
              'character': {'id': 'c1', 'name': 'Character'},
            },
          ],
        },
      ],
    });
    final client = VndbClient(dio: dio);

    final credits = await client.getCredits('v17');

    expect(credits.editions.single.eid, 2);
    expect(credits.staff.single.person.name, 'Writer');
    expect(credits.staff.single.role, 'scenario');
    expect(credits.staff.single.eid, 2);
    expect(credits.voices.single.staff?.id, 's2');
    expect(credits.voices.single.character.id, 'c1');
  });

  test(
    'random discovery applies safe content filters to both requests',
    () async {
      adapter.enqueueJson({
        'results': [
          {'id': 'v20'},
        ],
      });
      adapter.enqueueJson({
        'results': [
          {'id': 'v20', 'title': 'Random'},
        ],
      });
      final client = VndbClient(dio: dio);

      final novel = await client.getRandomNovel(disableExplicitContent: true);

      expect(novel.id, 'v20');
      expect(adapter.requests, hasLength(2));
      expect(adapter.requests.first.data['reverse'], isTrue);
      for (final request in adapter.requests) {
        expect(
          request.data['filters'],
          contains(
            equals([
              'tag',
              '=',
              ['g235', 2, 0],
            ]),
          ),
        );
      }
      expect(adapter.requests.last.data['filters'][1][1], '>=');
    },
  );

  test('details reports a missing visual novel', () async {
    adapter.enqueueJson({'results': []});
    final client = VndbClient(dio: dio);

    await expectLater(
      client.getVisualNovelDetails('v404'),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'message',
          contains('Visual novel not found'),
        ),
      ),
    );
  });

  test('wraps unsuccessful VNDB responses with endpoint context', () async {
    adapter.enqueueJson({'error': 'server failure'}, statusCode: 500);
    final client = VndbClient(dio: dio);

    await expectLater(
      client.searchVisualNovels(query: 'test', page: 1),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'message',
          contains('Failed to query VNDB API'),
        ),
      ),
    );
  });
}

class RecordingHttpClientAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final List<ResponseBody> _responses = [];

  void enqueueJson(
    Map<String, dynamic> body, {
    int statusCode = 200,
  }) {
    _responses.add(
      ResponseBody.fromString(
        jsonEncode(body),
        statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      ),
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);

    if (_responses.isEmpty) {
      throw StateError('No response queued for ${options.uri}.');
    }

    return _responses.removeAt(0);
  }

  @override
  void close({bool force = false}) {}
}
