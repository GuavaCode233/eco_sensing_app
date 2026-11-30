import 'package:eco_sensing_app/features/gamification/models/points_transaction.dart';
import 'package:eco_sensing_app/features/gamification/providers/gamification_config_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';

/// 目前使用者頭像顯示的字（暫時資料，個人頁 header 與排行榜共用）
const currentUserAvatarInitials = 'GU';

UserProfile _initialUser() => UserProfile(
  displayName: '林芭樂',
  name: '林芭樂',
  account: 'guava',
  email: 'guava@test.local',
  phone: '0912-345-678',
  company: 'TanAI Green Solutions',
  department: '業務部',
  totalExp: 3430, // Lv.7，本級 430 / 500
);

class CurrentUserProvider extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    // 初始化用戶資料，未來可改為從後端 API 獲取
    return _initialUser();
  }

  void updateProfile({
    String? displayName,
    String? email,
    String? phone,
    String? account,
  }) {
    state = state.copyWith(
      displayName: displayName,
      email: email,
      phone: phone,
      account: account,
    );
  }

  /// 發放 EXP 與點數，點數寫入錢包流水
  void addRewards({
    required int exp,
    required int points,
    required String description,
    PointsSource source = PointsSource.task,
  }) {
    if (exp > 0) state = state.copyWith(totalExp: state.totalExp + exp);
    ref
        .read(walletProvider.notifier)
        .earn(points: points, source: source, description: description);
  }

  /// 重置用戶為初始狀態（測試用）
  void resetUser() {
    state = _initialUser();
  }
}

final currentUserProvider = NotifierProvider<CurrentUserProvider, UserProfile>(
  () => CurrentUserProvider(),
);

/// 等級進度，由累計 EXP 推算
class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.expIntoLevel,
    required this.expPerLevel,
  });

  final int level;
  final int expIntoLevel; // 本級已累積 EXP
  final int expPerLevel;

  double get progress => (expIntoLevel / expPerLevel).clamp(0.0, 1.0);
}

final userLevelProvider = Provider<LevelProgress>((ref) {
  final totalExp = ref.watch(currentUserProvider.select((u) => u.totalExp));
  final config = ref.watch(gamificationConfigProvider);
  return LevelProgress(
    level: config.levelForExp(totalExp),
    expIntoLevel: config.expIntoLevel(totalExp),
    expPerLevel: config.expPerLevel,
  );
});
