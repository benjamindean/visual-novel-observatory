import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:visual_novel_observatory/core/api/network_notice_provider.dart';
import 'package:visual_novel_observatory/core/api/vndb_client.dart';
import 'package:visual_novel_observatory/core/api/vndb_read_cache.dart';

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

  test('label patches leave unrelated labels and the vote untouched', () async {
    adapter.enqueueJson({});
    await VndbClient(dio: dio).updateUserListEntry(
      vnId: 'v1',
      labelsToAdd: [10],
      labelsToRemove: [5],
    );
    final request = adapter.requests.single;

    expect(request.method, 'PATCH');
    expect(request.path, '/ulist/v1');
    expect(request.data, {
      'labels_set': [10],
      'labels_unset': [5],
    });
  });

  test('missing label data is not treated as an empty list', () async {
    adapter.enqueueJson({});

    await expectLater(
      VndbClient(dio: dio).getUserListLabels(),
      throwsFormatException,
    );
  });

  test('a single safe novel lookup uses a valid predicate', () async {
    adapter.enqueueJson({
      'results': [
        {'id': 'v1'},
      ],
      'more': false,
    });

    final visible = await VndbClient(dio: dio).getSafeNovelIds(['v1']);
    final filters = adapter.requests.single.data['filters'] as List;

    expect(visible, {'v1'});
    expect(filters.first, 'and');
    expect(filters[1], ['id', '=', 'v1']);
    expect(adapter.requests.single.data['results'], 1);
  });

  test('releases includes every page in newest-first order', () async {
    adapter.enqueueJson({
      'results': [
        {'id': 'r2', 'title': 'New release'},
      ],
      'more': true,
    });
    adapter.enqueueJson({
      'results': [
        {'id': 'r1', 'title': 'Old release'},
      ],
      'more': false,
    });

    final releases = await VndbClient(dio: dio).getReleases('v1');

    expect(releases.map((release) => release['id']), ['r2', 'r1']);
    expect(adapter.requests.map((request) => request.data['page']), [1, 2]);
    expect(
      adapter.requests.every((request) => request.path == '/release'),
      isTrue,
    );
  });

  test(
    'requests upcoming releases after the local date, earliest first',
    () async {
      adapter.enqueueJson({'results': [], 'more': false});

      await VndbClient(dio: dio).getReleases('v1', releasedAfter: '2026-12-11');

      final request = adapter.requests.single;

      expect(request.path, '/release');
      expect(request.data['filters'], [
        'and',
        [
          'vn',
          '=',
          ['id', '=', 'v1'],
        ],
        ['released', '>', '2026-12-11'],
      ]);
      expect(request.data['sort'], 'released');
      expect(request.data['reverse'], isFalse);
    },
  );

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
          'screenshots': [
            {
              'url': 'https://example.test/one.jpg',
              'release': {'id': 'r1', 'title': 'First edition'},
            },
            {'url': 'https://example.test/two.jpg', 'release': null},
          ],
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
    expect(body.containsKey('count'), isFalse);
    expect(body['sort'], 'searchrank');
    expect(body['reverse'], isFalse);
    expect(result['hasMore'], isTrue);
    expect(vns.single.id, 'v17');
    expect(vns.single.rating, 8.5);
    expect(body['fields'], contains('release{id,title,released}'));
    expect(vns.single.screenshots.first.release.title, 'First edition');
    expect(vns.single.screenshots.last.release, isNull);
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

  test('a saved feed can be hydrated after reopening its disk cache', () async {
    final directory = await Directory.systemTemp.createTemp('vndb_reads_');
    Hive.init(directory.path);
    addTearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });

    final box = await Hive.openBox<String>('read_cache');
    final writer = VndbReadCache(box);
    await writer.put('home:safe', {
      'results': [
        {'id': 'v17', 'title': 'Ever17'},
      ],
    });
    await box.close();

    final newBox = await Hive.openBox<String>('read_cache');
    final client = VndbClient(dio: dio, readCache: VndbReadCache(newBox));

    expect(client.readCachedVisualNovels('home:safe').single.title, 'Ever17');
    expect(adapter.requests, isEmpty);
  });

  test('reuses quote results without issuing another request', () async {
    adapter.enqueueJson({
      'results': [
        {'id': 'q1', 'quote': 'Saved quote', 'score': 1},
      ],
      'more': false,
    });
    final client = VndbClient(dio: dio, readCache: VndbReadCache());

    await client.getQuotes('v17', 1);
    final quotes = await client.getQuotes('v17', 1);

    expect(quotes.entries.single.quote, 'Saved quote');
    expect(adapter.requests, hasLength(1));
  });

  test('keeps the saved feed when an attempted refresh is offline', () async {
    adapter.enqueueJson({
      'results': [
        {'id': 'v17', 'title': 'Ever17'},
      ],
      'more': false,
    });
    var connectionFailures = 0;
    final client = VndbClient(
      dio: dio,
      readCache: VndbReadCache(),
      onConnectionFailure: () => connectionFailures++,
    );

    await client.getVisualNovels(filters: [], page: 1, cacheKey: 'home:safe');
    expect(client.readCachedVisualNovels('home:safe').single.title, 'Ever17');
    expect(connectionFailures, 0);

    adapter.failConnection = true;
    final fallback = await client.getVisualNovels(
      filters: [],
      page: 1,
      cacheKey: 'home:safe',
      refresh: true,
    );

    expect(fallback['vns'], hasLength(1));
    expect(fallback['isOfflineFallback'], isTrue);
    expect(connectionFailures, 1);
    expect(client.readCachedVisualNovels('home:unfiltered'), isEmpty);
  });

  test('a forced feed refresh skips a fresh cache and replaces it', () async {
    final client = VndbClient(dio: dio, readCache: VndbReadCache());

    adapter.enqueueJson({
      'results': [
        {'id': 'v17', 'title': 'Old result'},
      ],
    });
    await client.getVisualNovels(filters: [], page: 1, cacheKey: 'home:safe');

    adapter.enqueueJson({
      'results': [
        {'id': 'v17', 'title': 'New result'},
      ],
    });
    final result = await client.getVisualNovels(
      filters: [],
      page: 1,
      cacheKey: 'home:safe',
      refresh: true,
    );

    expect(adapter.requests, hasLength(2));
    expect(result['isOfflineFallback'], isNull);
    expect(
      client.readCachedVisualNovels('home:safe').single.title,
      'New result',
    );
  });

  test('one notice per outage and cache hits do not signal recovery', () async {
    final container = ProviderContainer.test(retry: retryVndbProvider);
    final notices = <bool>[];
    final monitor = container.read(networkNoticeProvider.notifier);
    final client = VndbClient(
      dio: dio,
      readCache: VndbReadCache(),
      onConnectionFailure: monitor.reportFailure,
      onNetworkResponse: monitor.reportResponse,
    );

    container.listen(
      networkNoticeProvider,
      (_, offline) => notices.add(offline),
    );

    adapter.enqueueJson({'results': []});
    await client.getQuotes('v17', 1);

    adapter.failConnection = true;
    await expectLater(client.getCredits('v17'), throwsA(isA<DioException>()));
    await client.getQuotes('v17', 1);
    await expectLater(client.getReleases('v17'), throwsA(isA<DioException>()));

    await Future<void>.delayed(NetworkNoticeNotifier.noticeDelay);
    expect(notices, [true]);

    adapter.failConnection = false;
    adapter.enqueueJson({'results': []});
    await client.getReleases('v17');

    adapter.failConnection = true;
    await expectLater(client.getCredits('v18'), throwsA(isA<DioException>()));

    await Future<void>.delayed(NetworkNoticeNotifier.noticeDelay);
    expect(notices, [true, false, true]);
  });

  testWidgets('a prompt response cancels a pending connection notice', (
    tester,
  ) async {
    final container = ProviderContainer.test();
    final monitor = container.read(networkNoticeProvider.notifier);
    final notices = <bool>[];

    container.listen(
      networkNoticeProvider,
      (_, unavailable) => notices.add(unavailable),
    );

    monitor.reportFailure();
    await tester.pump(const Duration(milliseconds: 300));
    monitor.reportResponse();
    await tester.pump(NetworkNoticeNotifier.noticeDelay);

    expect(notices, isEmpty);

    monitor.reportFailure();
    await tester.pump(NetworkNoticeNotifier.noticeDelay);
    monitor.reportFailure();
    await tester.pump(NetworkNoticeNotifier.noticeDelay);

    expect(notices, [true]);
  });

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
  bool failConnection = false;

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

    if (failConnection) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Offline',
      );
    }

    if (_responses.isEmpty) {
      throw StateError('No response queued for ${options.uri}.');
    }

    return _responses.removeAt(0);
  }

  @override
  void close({bool force = false}) {}
}
