import 'package:eco_sensing_app/features/gamification/providers/creature_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import 'package:eco_sensing_app/features/user/providers/current_user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('level is derived from total EXP', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(userLevelProvider).level, 7);
    expect(c.read(userLevelProvider).expIntoLevel, 430);
    c
        .read(currentUserProvider.notifier)
        .addRewards(exp: 100, points: 20, description: 't');
    expect(c.read(userLevelProvider).level, 8);
    expect(c.read(userLevelProvider).expIntoLevel, 30);
    expect(c.read(walletProvider).points, 880);
    expect(c.read(walletProvider).transactions.first.description, 't');
  });

  test('exchange respects monthly cap and balance', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final w = c.read(walletProvider.notifier);
    // seed: 860 points, 3 coins already exchanged this month (if seed is same month)
    expect(w.exchangeToCarbonCoins(9), false); // needs 900 points
    expect(w.exchangeToCarbonCoins(8), true);
    expect(c.read(walletProvider).points, 60);
    expect(c.read(walletProvider).carbonCoins, 1258);
  });

  test('creature collect caps at offline limit; upgrade spends points', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final n = c.read(creatureProvider.notifier);
    final hedgehog = c
        .read(creatureProvider)
        .creatures
        .firstWhere((x) => x.id == 'hedgehog');
    // rare Lv2: (5+1)*1.5 = 9/h, 9h elapsed capped to 8h = 72
    expect(n.pointsPerHourOf(hedgehog), 9);
    expect(n.collect('hedgehog'), 72);
    expect(c.read(walletProvider).points, 932);
    expect(n.upgrade('hedgehog'), true); // cost 400
    expect(c.read(walletProvider).points, 532);
  });
}
