import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eco_sensing_app/core/config/app_config.dart';
import 'package:eco_sensing_app/core/network/api_client.dart';
import 'package:eco_sensing_app/core/utils/auth_storage.dart';
import 'package:eco_sensing_app/features/device_binding/data/agent_binding_api.dart';
import 'package:eco_sensing_app/features/device_binding/models/device_binding.dart';

AgentBindingApi _api(MockClientHandler handler) =>
    AgentBindingApi(ApiClient(httpClient: MockClient(handler)));

void main() {
  setUp(() {
    AuthStorage.isDevelopmentSession = false;
    AuthStorage.saveAccessToken('app-access-token');
  });

  group('bind', () {
    test(
      'POSTs exactly {"code": ...} with Bearer and no other fields',
      () async {
        late http.Request sent;
        final api = _api((request) async {
          sent = request;
          return http.Response('{"status":"consumed"}', 200);
        });

        expect(await api.bind('code-123'), BindOutcome.bound);
        expect(sent.method, 'POST');
        expect(sent.url.toString(), '${AppConfig.apiBaseUrl}/api/agent/bind');
        expect(sent.headers['Authorization'], 'Bearer app-access-token');
        // 硬性約束 §2.1：body 只帶 code，絕不帶 employee_id。
        expect(jsonDecode(sent.body), {'code': 'code-123'});
      },
    );

    test('404 maps to codeInvalid', () async {
      final api = _api(
        (_) async => http.Response(
          '{"detail":"Binding code not found or expired"}',
          404,
        ),
      );
      expect(await api.bind('stale'), BindOutcome.codeInvalid);
    });

    test('other status codes throw without retrying POST', () async {
      var calls = 0;
      final api = _api((_) async {
        calls++;
        return http.Response('{"detail":"boom"}', 500);
      });
      await expectLater(
        api.bind('c'),
        throwsA(isA<AgentBindingApiException>()),
      );
      expect(calls, 1);
    });

    test('network failure becomes AgentBindingApiException', () async {
      final api = _api((_) async => throw http.ClientException('offline'));
      await expectLater(
        api.bind('c'),
        throwsA(isA<AgentBindingApiException>()),
      );
    });
  });

  group('listBindings', () {
    test('parses bindings', () async {
      final api = _api((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, endsWith('/api/agent/device-bindings'));
        return http.Response(
          jsonEncode([
            {
              'id': 'b1',
              'device_id': 'd1',
              'status': 'active',
              'bound_at': '2026-11-29T08:00:00Z',
              'last_seen': '2026-11-29T09:00:00Z',
              'revoked_at': null,
            },
            {
              'id': 'b0',
              'device_id': 'd0',
              'status': 'revoked',
              'bound_at': '2026-11-01T08:00:00Z',
              'last_seen': null,
              'revoked_at': '2026-11-20T08:00:00Z',
            },
          ]),
          200,
        );
      });

      final items = await api.listBindings();
      expect(items, hasLength(2));
      expect(items[0].id, 'b1');
      expect(items[0].status, DeviceBindingStatus.active);
      expect(items[0].lastSeen, isNotNull);
      expect(items[1].isActive, isFalse);
      expect(items[1].lastSeen, isNull);
      expect(items[1].revokedAt, isNotNull);
    });

    test('malformed body throws', () async {
      final api = _api((_) async => http.Response('{"not":"a list"}', 200));
      await expectLater(
        api.listBindings(),
        throwsA(isA<AgentBindingApiException>()),
      );
    });
  });

  group('revoke', () {
    test('POSTs to revoke path with no body', () async {
      late http.Request sent;
      final api = _api((request) async {
        sent = request;
        return http.Response('{"revoked":true}', 200);
      });
      expect(await api.revoke('b1'), RevokeOutcome.revoked);
      expect(sent.method, 'POST');
      expect(sent.url.path, endsWith('/api/agent/device-bindings/b1/revoke'));
      expect(sent.body, isEmpty);
    });

    test('{"revoked": false} maps to alreadyRevoked', () async {
      final api = _api((_) async => http.Response('{"revoked":false}', 200));
      expect(await api.revoke('b1'), RevokeOutcome.alreadyRevoked);
    });

    test('404 maps to notFound', () async {
      final api = _api((_) async => http.Response('{"detail":"x"}', 404));
      expect(await api.revoke('someone-else'), RevokeOutcome.notFound);
    });
  });
}
