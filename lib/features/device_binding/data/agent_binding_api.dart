import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:eco_sensing_app/core/network/api_client.dart';
import 'package:eco_sensing_app/features/auth/data/auth_api.dart';
import '../models/device_binding.dart';

/// 綁定 API 的可呈現錯誤（網路、伺服器、格式）。
///
/// 登入失效不在此列：[ApiClient] 換發被拒時拋 [SessionExpiredException]
/// 並已觸發根層導回登入頁，這裡原樣往上拋。
class AgentBindingApiException implements Exception {
  const AgentBindingApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

enum BindOutcome {
  /// 200：綁定成功，Agent 會在數秒內自行領走 token。
  bound,

  /// 404：碼不存在、過期、已被使用，或並發時被搶先。
  codeInvalid,
}

enum RevokeOutcome {
  /// `{"revoked": true}`
  revoked,

  /// `{"revoked": false}`：本來就已撤銷。
  alreadyRevoked,

  /// 404：不存在，或不是本人的綁定。
  notFound,
}

/// App 端的 Eco-Agent 綁定端點（prefix `/api/agent`）。
///
/// 一律經 [ApiClient] 帶 Bearer；身份只由 token 解出，body 絕不帶
/// `employee_id`（v33 §4.4.2、§8.5 [A3]）。
class AgentBindingApi {
  const AgentBindingApi(
    this._client, {
    this.timeout = const Duration(seconds: 60),
  });

  final ApiClient _client;

  /// HF Space 冷啟動時第一個請求可能很慢，因此給較寬的逾時。
  final Duration timeout;

  static const _prefix = '/api/agent';

  /// ② 掃碼核銷：`POST /api/agent/bind`，body 只有 `{code}`。
  Future<BindOutcome> bind(String code) async {
    final response = await _call(
      () => _client.post('$_prefix/bind', body: {'code': code}),
      // POST 不自動重送：回應遺失時後端可能已完成綁定。
      timeoutMessage: '連線逾時。請查看電腦端綁定頁是否已顯示「已綁定」，若沒有請重新整理後再掃一次。',
    );
    switch (response.statusCode) {
      case 200:
        return BindOutcome.bound;
      case 404:
        return BindOutcome.codeInvalid;
      default:
        throw AgentBindingApiException('綁定失敗，請稍後再試（${response.statusCode}）');
    }
  }

  /// 列出本人綁定（由新到舊）：`GET /api/agent/device-bindings`。
  Future<List<DeviceBinding>> listBindings() async {
    final response = await _call(
      () => _client.get('$_prefix/device-bindings'),
      timeoutMessage: '連線逾時，請稍後再試。',
    );
    if (response.statusCode != 200) {
      throw AgentBindingApiException('讀取裝置清單失敗（${response.statusCode}）');
    }
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is! List) throw const FormatException();
      return body
          .cast<Map<String, dynamic>>()
          .map(DeviceBinding.fromJson)
          .toList(growable: false);
    } on Object {
      throw const AgentBindingApiException('伺服器回傳格式不正確。');
    }
  }

  /// 遠端撤銷：`POST /api/agent/device-bindings/{id}/revoke`，無 body。
  Future<RevokeOutcome> revoke(String deviceBindingId) async {
    final response = await _call(
      () => _client.post(
        '$_prefix/device-bindings/${Uri.encodeComponent(deviceBindingId)}/revoke',
      ),
      timeoutMessage: '連線逾時，請重新整理清單確認是否已撤銷。',
    );
    switch (response.statusCode) {
      case 200:
        final dynamic body;
        try {
          body = jsonDecode(response.body);
        } on FormatException {
          throw const AgentBindingApiException('伺服器回傳格式不正確。');
        }
        if (body is! Map || body['revoked'] is! bool) {
          throw const AgentBindingApiException('伺服器回傳格式不正確。');
        }
        return body['revoked'] == true
            ? RevokeOutcome.revoked
            : RevokeOutcome.alreadyRevoked;
      case 404:
        return RevokeOutcome.notFound;
      default:
        throw AgentBindingApiException('撤銷失敗，請稍後再試（${response.statusCode}）');
    }
  }

  Future<http.Response> _call(
    Future<http.Response> Function() send, {
    required String timeoutMessage,
  }) async {
    try {
      return await send().timeout(timeout);
    } on TimeoutException {
      throw AgentBindingApiException(timeoutMessage);
    } on AuthNetworkException catch (e) {
      throw AgentBindingApiException(e.message);
    } on http.ClientException {
      throw const AgentBindingApiException('無法連線到伺服器，請確認網路後再試。');
    } on SocketException {
      throw const AgentBindingApiException('無法連線到伺服器，請確認網路後再試。');
    }
  }
}
