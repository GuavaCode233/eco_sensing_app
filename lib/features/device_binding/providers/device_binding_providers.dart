import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/network/api_client_provider.dart';
import '../data/agent_binding_api.dart';
import '../models/device_binding.dart';

/// 測試時可 override 成接假 `http.Client` 的版本。
final agentBindingApiProvider = Provider<AgentBindingApi>((ref) {
  return AgentBindingApi(ref.watch(apiClientProvider));
});

/// 「我的裝置」清單；撤銷或綁定成功後 `ref.invalidate` 重新載入。
final deviceBindingsProvider = FutureProvider.autoDispose<List<DeviceBinding>>((
  ref,
) {
  return ref.watch(agentBindingApiProvider).listBindings();
});
