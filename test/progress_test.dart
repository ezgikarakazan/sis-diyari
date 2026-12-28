import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/data/progress_store.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  test('progress survives closing and reopening the game', () async {
    final store = await DeviceProgressStore.open() as DeviceProgressStore;
    for (var gold = 1; gold <= 20; gold++) {
      store.update((now) => now.copyWith(gold: gold));
    }
    store.update(
      (now) => now.copyWith(
        army: 110,
        storySeen: true,
        muted: true,
        castles: {
          fractionCastle.id: const CastleProgress(
            securedRegions: 9,
            bestStars: 2,
          ),
        },
      ),
    );
    await store.written;

    final reopened = (await DeviceProgressStore.open()).value;
    expect((reopened.gold, reopened.army), (20, 110));
    expect((reopened.storySeen, reopened.muted), (true, true));
    final castle = reopened.castle(fractionCastle.id);
    expect((castle.securedRegions, castle.bestStars), (9, 2));
  });

  test('unreadable data starts a new game and is set aside', () async {
    final preferences = SharedPreferencesAsync();
    await preferences.setString('progress', '{broken');
    final store = await DeviceProgressStore.open();
    expect(store.value.army, BattleRules.startingArmy);
    expect(await preferences.getString('progress_broken'), '{broken');
  });

  test('odd values fall back to those of a new game', () {
    final progress = Progress.fromJson(
      jsonDecode(
        '{"gold":-5,"army":"many","storySeen":1,'
        '"castles":{"a":{"bestStars":99},"b":3}}',
      ) as Map<String, Object?>,
    );
    expect((progress.gold, progress.army), (0, BattleRules.startingArmy));
    expect(progress.storySeen, isFalse);
    expect(progress.castle('a').bestStars, 3);
    expect(progress.castle('b').freed, isFalse);
  });

  test('a worse battle does not lower the stars', () {
    final battle = Battle(castle: fractionCastle, gold: 5, random: Random(1));
    final progress = const Progress(
      castles: {
        'math5-fraction-bridge': CastleProgress(
          securedRegions: 9,
          bestStars: 3,
        ),
      },
    ).withBattle(battle);
    expect(progress.castle(fractionCastle.id).bestStars, 3);
    expect(progress.gold, 5);
  });
}
