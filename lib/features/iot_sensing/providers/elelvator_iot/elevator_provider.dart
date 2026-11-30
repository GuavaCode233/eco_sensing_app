import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 電梯碳排 provider

class ElevatorState {
  final int? entryFloor;
  ElevatorState({this.entryFloor});
}

class ElevatorNotifier extends Notifier<ElevatorState> {
  @override
  ElevatorState build() {
    return ElevatorState(entryFloor: null);
  }

  /// 接收到 NFC 掃描事件，記錄進入的樓層
  void recordNfcScan(int currentScannedFloor) {
    if (state.entryFloor == null) {
      // 第一次掃描，記錄進入的樓層
      state = ElevatorState(entryFloor: currentScannedFloor);
    } else {
      // 已經有進入樓層，這次掃描是離開，重置狀態。
      // 電梯模組 v31 停用（context 4.3 [D6]），不發放任何 EXP／點數。
      state = ElevatorState(entryFloor: null);
    }
  }
}

final elevatorProvider = NotifierProvider<ElevatorNotifier, ElevatorState>(() {
  return ElevatorNotifier();
});
