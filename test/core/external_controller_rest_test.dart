import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/external_controller.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

Future<HttpServer> _serve(
  FutureOr<void> Function(HttpRequest request) handle,
) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    try {
      await handle(request);
    } catch (_) {
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      } catch (_) {}
    }
  });
  return server;
}

Future<void> _serveJson(HttpRequest request, Object json) async {
  request.response.headers.contentType = ContentType.json;
  request.response.write(jsonEncode(json));
  await request.response.close();
}

Map<String, Object?> _proxiesPayload({bool globalIsGroup = true}) {
  return {
    'proxies': {
      'node-a': {'name': 'node-a', 'type': 'ss'},
      'Auto': {
        'name': 'Auto',
        'type': 'URLTest',
        'all': ['node-a', 'node-b'],
        'now': 'node-a',
      },
      'node-b': {'name': 'node-b', 'type': 'vmess'},
      'Manual': {
        'name': 'Manual',
        'type': 'Selector',
        'all': ['node-b'],
        'now': 'node-b',
      },
      'GLOBAL': {
        'name': 'GLOBAL',
        'type': globalIsGroup ? 'Selector' : 'Direct',
        'all': ['node-a', 'node-b'],
        'now': 'node-a',
      },
    },
  };
}

const _rulesPayload = {
  'rules': [
    {'type': 'DOMAIN-SUFFIX', 'payload': 'example.com', 'proxy': 'Auto'},
    {'type': 'DOMAIN-KEYWORD', 'payload': 'google', 'proxy': 'Manual'},
    {'type': 'MATCH', 'payload': '', 'proxy': 'DIRECT'},
  ],
};

const _proxyProvidersPayload = {
  'providers': {
    'airport': {
      'name': 'airport',
      'type': 'Proxy',
      'vehicleType': 'HTTP',
      'updatedAt': '2026-12-02T10:00:00.000Z',
      'subscriptionInfo': {
        'Upload': 100,
        'Download': 200,
        'Total': 1000,
        'Expire': 1796000000,
      },
      'proxies': [
        {'name': 'node-a', 'type': 'ss'},
        {'name': 'node-b', 'type': 'vmess'},
      ],
    },
    'shared': {
      'name': 'shared',
      'type': 'Proxy',
      'vehicleType': 'File',
      'updatedAt': '2026-12-01T08:30:00.000Z',
      'proxies': [
        {'name': 'node-a', 'type': 'ss'},
      ],
    },
    'broken': {
      'name': 'broken',
      'type': 'Proxy',
      'vehicleType': 'HTTP',
      'updatedAt': 'not-a-date',
      'proxies': [],
    },
    'stale': {
      'name': 'stale',
      'type': 'Proxy',
      'vehicleType': 'HTTP',
      'proxies': [],
    },
    'inline': {
      'name': 'inline',
      'type': 'Proxy',
      'vehicleType': 'Compatible',
      'updatedAt': '2026-12-02T10:00:00.000Z',
      'proxies': [],
    },
  },
};

const _ruleProvidersPayload = {
  'providers': {
    'shared': {
      'name': 'shared',
      'type': 'Rule',
      'vehicleType': 'HTTP',
      'updatedAt': '2026-12-01T09:00:00.000Z',
      'ruleCount': 500,
    },
    'ads': {
      'name': 'ads',
      'type': 'Rule',
      'vehicleType': 'HTTP',
      'updatedAt': '2026-12-02T11:00:00.000Z',
      'ruleCount': 1200,
    },
  },
};

Future<HttpServer> _serveRest({bool globalIsGroup = true}) {
  return _serve((request) async {
    switch (request.uri.path) {
      case '/proxies':
        await _serveJson(
          request,
          _proxiesPayload(globalIsGroup: globalIsGroup),
        );
      case '/rules':
        await _serveJson(request, _rulesPayload);
      case '/providers/proxies':
        await _serveJson(request, _proxyProvidersPayload);
      case '/providers/rules':
        await _serveJson(request, _ruleProvidersPayload);
      case '/route/watch':
        await _serveJson(request, {
          'core-epoch': 3,
          'route-version': 5,
          'running': true,
        });
      case '/reset/resolver':
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();
      case '/providers/proxies/airport':
      case '/providers/rules/ads':
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();
      case '/configs/geo':
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();
      default:
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
    }
  });
}

ExternalControllerClient _client(HttpServer server, {String secret = ''}) {
  return ExternalControllerClient(
    baseUri: Uri.parse('http://127.0.0.1:${server.port}'),
    secret: secret,
  );
}

void main() {
  group('ExternalControllerClient.fetchProxiesData', () {
    late HttpServer server;
    late ExternalControllerClient client;

    setUp(() async {
      server = await _serveRest();
      client = _client(server);
    });

    tearDown(() async {
      client.close();
      await server.close(force: true);
    });

    test('lists groups in JSON order with an unlisted GLOBAL first', () async {
      final data = await client.fetchProxiesData();

      expect(data, isNotNull);
      expect(data!.all, ['GLOBAL', 'Auto', 'Manual']);
      expect(data.proxies.keys, containsAll(['node-a', 'node-b']));
      expect(data.proxies['Auto'], isA<Map>());
      expect((data.proxies['Auto'] as Map)['now'], 'node-a');
      expect((data.proxies['Auto'] as Map)['all'], ['node-a', 'node-b']);
    });

    test('keeps the caller order and drops unknown names', () async {
      final data = await client.fetchProxiesData(
        orderedGroupNames: ['Manual', 'Auto', 'Missing'],
      );

      expect(data, isNotNull);
      expect(data!.all, ['GLOBAL', 'Manual', 'Auto']);
    });

    test('keeps a listed GLOBAL in place', () async {
      final data = await client.fetchProxiesData(
        orderedGroupNames: ['Auto', 'GLOBAL'],
      );

      expect(data, isNotNull);
      expect(data!.all, ['Auto', 'GLOBAL', 'Manual']);
    });

    test('omits a GLOBAL that is not a group', () async {
      await server.close(force: true);
      server = await _serveRest(globalIsGroup: false);
      client = _client(server);

      final data = await client.fetchProxiesData();

      expect(data, isNotNull);
      expect(data!.all, ['Auto', 'Manual']);
    });

    test('builds groups from the fetched data', () async {
      final data = await client.fetchProxiesData();
      expect(data, isNotNull);

      final groups = await buildGroups(
        ComputeGroupsState(
          proxiesData: data!,
          sortType: ProxiesSortType.none,
          delayMap: const {},
          selectedMap: const {},
          defaultTestUrl: '',
          mode: Mode.global,
        ),
      );

      expect(groups.map((group) => group.name), ['GLOBAL', 'Auto', 'Manual']);
      expect(groups[0].type, GroupType.Selector);
      expect(groups[0].all.map((proxy) => proxy.name), ['node-a', 'node-b']);
      expect(groups[1].type, GroupType.URLTest);
      expect(groups[1].now, 'node-a');
      expect(groups[2].type, GroupType.Selector);
      expect(groups[2].all.map((proxy) => proxy.name), ['node-b']);
    });

    test('returns empty data for an empty proxy map', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        await _serveJson(request, {'proxies': <String, Object?>{}});
      });
      client = _client(server);

      final data = await client.fetchProxiesData();

      expect(data, isNotNull);
      expect(data!.proxies, isEmpty);
      expect(data.all, isEmpty);
    });

    test('sends the secret as a bearer token when set', () async {
      var seenAuth = '';
      await server.close(force: true);
      server = await _serve((request) async {
        seenAuth = request.headers.value(HttpHeaders.authorizationHeader) ?? '';
        await _serveJson(request, _proxiesPayload());
      });
      final authed = _client(server, secret: 's3cret');
      addTearDown(authed.close);

      final data = await authed.fetchProxiesData();

      expect(data, isNotNull);
      expect(seenAuth, 'Bearer s3cret');
    });

    test('returns null when the controller answers 404', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      });
      client = _client(server);

      expect(await client.fetchProxiesData(), isNull);
    });

    test('returns null on a malformed body', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.write('not json');
        await request.response.close();
      });
      client = _client(server);

      expect(await client.fetchProxiesData(), isNull);
    });

    test('returns null when nothing listens', () async {
      final port = server.port;
      await server.close(force: true);
      final dead = ExternalControllerClient(
        baseUri: Uri.parse('http://127.0.0.1:$port'),
      );
      addTearDown(dead.close);

      expect(await dead.fetchProxiesData(), isNull);
    });
  });

  group('ExternalControllerClient.fetchRules', () {
    late HttpServer server;
    late ExternalControllerClient client;

    setUp(() async {
      server = await _serveRest();
      client = _client(server);
    });

    tearDown(() async {
      client.close();
      await server.close(force: true);
    });

    test('reads the rule list with type and payload', () async {
      final table = await client.fetchRules();

      expect(table, isNotNull);
      expect(table!.length, 3);
      expect(
        table.holds(0, type: 'DOMAIN-SUFFIX', payload: 'example.com'),
        isTrue,
      );
      expect(table.holds(1, type: 'DOMAIN-KEYWORD', payload: 'google'), isTrue);
      expect(table.holds(2, type: 'MATCH', payload: ''), isTrue);
      expect(table.holds(0, type: 'MATCH', payload: ''), isFalse);
    });

    test('returns null when the rules key is missing', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        await _serveJson(request, <String, Object?>{});
      });
      client = _client(server);

      expect(await client.fetchRules(), isNull);
    });

    test('returns null when rules is not a list', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        await _serveJson(request, {'rules': 'nope'});
      });
      client = _client(server);

      expect(await client.fetchRules(), isNull);
    });

    test('returns null when the controller answers 404', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      });
      client = _client(server);

      expect(await client.fetchRules(), isNull);
    });

    test('returns null when nothing listens', () async {
      final port = server.port;
      await server.close(force: true);
      final dead = ExternalControllerClient(
        baseUri: Uri.parse('http://127.0.0.1:$port'),
      );
      addTearDown(dead.close);

      expect(await dead.fetchRules(), isNull);
    });
  });

  group('ExternalControllerClient.fetchProviders', () {
    late HttpServer server;
    late ExternalControllerClient client;

    setUp(() async {
      server = await _serveRest();
      client = _client(server);
    });

    tearDown(() async {
      client.close();
      await server.close(force: true);
    });

    test('merges both endpoints with the first entry winning', () async {
      final providers = await client.fetchProviders();

      expect(providers, isNotNull);
      expect(providers!.map((provider) => provider.name), [
        'airport',
        'shared',
        'ads',
      ]);

      final airport = providers[0];
      expect(airport.type, 'Proxy');
      expect(airport.vehicleType, 'HTTP');
      expect(airport.count, 2);
      expect(airport.updateAt, DateTime.utc(2026, 12, 2, 10));
      expect(airport.subscriptionInfo?.upload, 100);
      expect(airport.subscriptionInfo?.download, 200);
      expect(airport.subscriptionInfo?.total, 1000);
      expect(airport.subscriptionInfo?.expire, 1796000000);
      expect(airport.path, isNull);

      final shared = providers[1];
      expect(shared.type, 'Proxy');
      expect(shared.vehicleType, 'File');
      expect(shared.count, 1);
      expect(shared.subscriptionInfo, isNull);

      final ads = providers[2];
      expect(ads.type, 'Rule');
      expect(ads.vehicleType, 'HTTP');
      expect(ads.count, 1200);
      expect(ads.updateAt, DateTime.utc(2026, 12, 2, 11));
    });

    test('returns the working leg when one endpoint fails', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        if (request.uri.path == '/providers/rules') {
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
          return;
        }
        await _serveJson(request, _proxyProvidersPayload);
      });
      client = _client(server);

      final providers = await client.fetchProviders();

      expect(providers, isNotNull);
      expect(providers!.map((provider) => provider.name), [
        'airport',
        'shared',
      ]);
    });

    test('returns null when both endpoints fail', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      });
      client = _client(server);

      expect(await client.fetchProviders(), isNull);
    });

    test('returns null on a malformed body', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.write('not json');
        await request.response.close();
      });
      client = _client(server);

      expect(await client.fetchProviders(), isNull);
    });

    test('returns null when nothing listens', () async {
      final port = server.port;
      await server.close(force: true);
      final dead = ExternalControllerClient(
        baseUri: Uri.parse('http://127.0.0.1:$port'),
      );
      addTearDown(dead.close);

      expect(await dead.fetchProviders(), isNull);
    });
  });

  group('ExternalControllerClient.fetchProvider', () {
    late HttpServer server;
    late ExternalControllerClient client;

    setUp(() async {
      server = await _serveRest();
      client = _client(server);
    });

    tearDown(() async {
      client.close();
      await server.close(force: true);
    });

    test('finds a provider by name', () async {
      final provider = await client.fetchProvider('airport');

      expect(provider, isNotNull);
      expect(provider!.name, 'airport');
      expect(provider.type, 'Proxy');
      expect(provider.count, 2);
    });

    test('returns null for an unknown name', () async {
      expect(await client.fetchProvider('no-such-provider'), isNull);
    });

    test('returns null when nothing listens', () async {
      final port = server.port;
      await server.close(force: true);
      final dead = ExternalControllerClient(
        baseUri: Uri.parse('http://127.0.0.1:$port'),
      );
      addTearDown(dead.close);

      expect(await dead.fetchProvider('airport'), isNull);
    });
  });

  group('ExternalControllerClient.fetchRouteWatch', () {
    late HttpServer server;
    late ExternalControllerClient client;

    setUp(() async {
      server = await _serveRest();
      client = _client(server);
    });

    tearDown(() async {
      client.close();
      await server.close(force: true);
    });

    test('reads the snapshot the core answers', () async {
      final snapshot = await client.fetchRouteWatch(true);

      expect(snapshot, isNotNull);
      expect(snapshot!.coreEpoch, 3);
      expect(snapshot.routeVersion, 5);
      expect(snapshot.running, isTrue);
    });

    test('returns null when the controller answers 404', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      });
      client = _client(server);

      expect(await client.fetchRouteWatch(true), isNull);
    });

    test('returns null when nothing listens', () async {
      final port = server.port;
      await server.close(force: true);
      final dead = ExternalControllerClient(
        baseUri: Uri.parse('http://127.0.0.1:$port'),
      );
      addTearDown(dead.close);

      expect(await dead.fetchRouteWatch(true), isNull);
    });
  });

  group('ExternalControllerClient.fetchResetResolver', () {
    late HttpServer server;
    late ExternalControllerClient client;

    setUp(() async {
      server = await _serveRest();
      client = _client(server);
    });

    tearDown(() async {
      client.close();
      await server.close(force: true);
    });

    test('answers true on 204', () async {
      expect(await client.fetchResetResolver(), isTrue);
    });

    test('answers false when the controller answers 500', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      });
      client = _client(server);

      expect(await client.fetchResetResolver(), isFalse);
    });
  });

  group('ExternalControllerClient.updateProvider', () {
    late HttpServer server;
    late ExternalControllerClient client;

    setUp(() async {
      server = await _serveRest();
      client = _client(server);
    });

    tearDown(() async {
      client.close();
      await server.close(force: true);
    });

    test('updates a proxy provider', () async {
      expect(await client.updateProvider('airport', isRule: false), isTrue);
    });

    test('updates a rule provider', () async {
      expect(await client.updateProvider('ads', isRule: true), isTrue);
    });

    test('answers false for an unknown provider', () async {
      expect(
        await client.updateProvider('no-such-provider', isRule: false),
        isFalse,
      );
    });

    test('runs concurrent updates one at a time', () async {
      await server.close(force: true);
      var active = 0;
      var maxActive = 0;
      server = await _serve((request) async {
        active++;
        maxActive = active > maxActive ? active : maxActive;
        await Future.delayed(const Duration(milliseconds: 300));
        active--;
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();
      });
      client = _client(server);

      final results = await Future.wait([
        client.updateProvider('first', isRule: true),
        client.updateProvider('second', isRule: true),
      ]);
      expect(results, [true, true]);
      expect(maxActive, 1);
    });
  });

  group('ExternalControllerClient.updateGeoDatabases', () {
    late HttpServer server;
    late ExternalControllerClient client;

    setUp(() async {
      server = await _serveRest();
      client = _client(server);
    });

    tearDown(() async {
      client.close();
      await server.close(force: true);
    });

    test('answers true on 204', () async {
      expect(await client.updateGeoDatabases(), isTrue);
    });

    test('answers false when the controller answers 500', () async {
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      });
      client = _client(server);

      expect(await client.updateGeoDatabases(), isFalse);
    });

    test('logs the core reason when the 500 carries one', () async {
      final logs = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
      addTearDown(() => debugPrint = originalDebugPrint);
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.statusCode = HttpStatus.internalServerError;
        await _serveJson(request, {
          'message': "can't download GeoIP database file: timeout",
        });
      });
      client = _client(server);

      expect(await client.updateGeoDatabases(), isFalse);
      expect(
        logs,
        contains(
          '[APP] 9090 update-geo failed: HTTP 500: '
          "can't download GeoIP database file: timeout",
        ),
      );
    });

    test('logs a tunnel-probe snapshot on the first failure', () async {
      final logs = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
      addTearDown(() => debugPrint = originalDebugPrint);
      await server.close(force: true);
      server = await _serve((request) async {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      });
      client = _client(server);

      expect(await client.updateGeoDatabases(), isFalse);
      expect(
        logs.any(
          (log) =>
              log.startsWith('[APP] tunnel-probe update-geo failed: HTTP 500'),
        ),
        isTrue,
      );
    });

    test('lastOk in the probe snapshot is the last success', () async {
      final logs = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
      addTearDown(() => debugPrint = originalDebugPrint);
      var failing = false;
      await server.close(force: true);
      server = await _serve((request) async {
        if (failing) {
          request.response.statusCode = HttpStatus.internalServerError;
          await request.response.close();
          return;
        }
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();
      });
      client = _client(server);

      expect(await client.updateGeoDatabases(), isTrue);
      failing = true;
      expect(await client.updateGeoDatabases(), isFalse);
      expect(
        logs.any(
          (log) => log.contains(
            'tunnel-probe update-geo failed: HTTP 500 | '
            'failing=[update-geo] refusedStreak=0 lastOk=0s ago',
          ),
        ),
        isTrue,
      );
    });

    test(
      'snapshot names the provider updating when another key fails',
      () async {
        final logs = <String>[];
        final originalDebugPrint = debugPrint;
        debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
        addTearDown(() => debugPrint = originalDebugPrint);
        await server.close(force: true);
        server = await _serve((request) async {
          if (request.uri.path.contains('/providers/')) {
            await Future.delayed(const Duration(seconds: 5));
            return;
          }
          request.response.statusCode = HttpStatus.internalServerError;
          await request.response.close();
        });
        client = _client(server);

        final updating = client.updateProvider(
          'microsoft_domain',
          isRule: true,
        );
        await Future.delayed(const Duration(milliseconds: 100));
        expect(await client.updateGeoDatabases(), isFalse);
        expect(
          logs.any(
            (log) => log.contains(
              'tunnel-probe update-geo failed: HTTP 500 | '
              'failing=[update-geo] refusedStreak=0 lastOk=never '
              'updating=[microsoft_domain]',
            ),
          ),
          isTrue,
        );
        await server.close(force: true);
        expect(await updating, isFalse);
      },
    );
  });

  group('ExternalControllerClient.fetchDelay failure verdicts', () {
    test('a 503 without a delay reads as timed out', () async {
      final server = await _serve((request) async {
        request.response.statusCode = HttpStatus.serviceUnavailable;
        await _serveJson(request, {
          'message': 'An error occurred in the delay test',
        });
      });
      final client = _client(server);
      addTearDown(() async {
        client.close();
        await server.close(force: true);
      });

      expect(
        await client.fetchDelay(
          proxyName: 'node-a',
          testUrl: 'http://example.com',
          timeout: 1000,
        ),
        delayTimedOutValue,
      );
    });

    test('a 503 carrying a delay returns that delay', () async {
      final server = await _serve((request) async {
        request.response.statusCode = HttpStatus.serviceUnavailable;
        await _serveJson(request, {'delay': 42});
      });
      final client = _client(server);
      addTearDown(() async {
        client.close();
        await server.close(force: true);
      });

      expect(
        await client.fetchDelay(
          proxyName: 'node-a',
          testUrl: 'http://example.com',
          timeout: 1000,
        ),
        42,
      );
    });

    test('a 504 reads as timed out', () async {
      final server = await _serve((request) async {
        request.response.statusCode = HttpStatus.gatewayTimeout;
        await _serveJson(request, {'message': 'request timeout'});
      });
      final client = _client(server);
      addTearDown(() async {
        client.close();
        await server.close(force: true);
      });

      expect(
        await client.fetchDelay(
          proxyName: 'node-a',
          testUrl: 'http://example.com',
          timeout: 1000,
        ),
        delayTimedOutValue,
      );
    });
  });
}
