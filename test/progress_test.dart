import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sis_diyari/content/chests.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/data/progress_store.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/medal.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';
import 'package:sis_diyari/domain/ware.dart';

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

  test('clothes, counts, topics, exams and badges are saved', () {
    var progress = const Progress(grade: 6, gold: 500)
        .get(Ware.cloakRed)
        .get(Ware.bannerRed)
        .get(Ware.fountain)
        .get(Ware.cloakBlue)
        .finishExam(9, 12, 20)
        .copyWith(medalsSeen: {Medal.siege});
    expect(progress.worn, {Ware.bannerRed, Ware.cloakBlue});

    // A slip counts as asked but not as right, the second try not at all.
    final battle = progress.startExamQuestion(
      fractionCastle,
      fractionCastle.templates.first.topic,
    )..choose(Difficulty.easy);
    final wrong = battle.question!.choices.firstWhere(
      (c) => c != battle.question!.answer,
    );
    for (final answer in [wrong, battle.question!.answer]) {
      progress = progress.afterAnswer(
        battle,
        battle.answer(answer),
        20,
        practice: true,
      );
    }
    final record = progress.topic(fractionCastle.id, battle.topic!);
    expect((record.right, record.asked), (0, 1));
    expect(progress.countOf(Count.right), 1);

    final again = Progress.fromJson(
      jsonDecode(jsonEncode(progress.toJson())) as Map<String, Object?>,
    );
    expect(again.toJson(), progress.toJson());
    expect(again.exams.single.right, 9);

    for (var i = 0; i < 30; i++) {
      progress = progress.finishExam(1, 12, 21);
    }
    expect(progress.exams, hasLength(20));
  });

  test('a better barracks brings more units', () {
    var progress = const Progress(gold: 5000).build(Building.barracks);
    expect(progress.units, {Unit.archer, Unit.shieldBearer});
    progress = progress.upgrade(Building.barracks);
    expect(progress.units, hasLength(4));
    progress = progress.upgrade(Building.barracks);
    expect(progress.units, Unit.values.toSet());
  });

  test('every chest has a riddle of its own', () {
    final random = Random(1);
    for (final grade in Progress.grades) {
      final scenes = {
        for (final chest in chestsOf(grade))
          chestCastle(chest).riddle(random).scene,
      };
      expect(scenes, hasLength(8));
    }
    final progress = const Progress(grade: 5)
        .missChest('b', 7)
        .openChest('a')
        .openChest('a');
    expect(progress.gold, Progress.chestGold);
    final again = Progress.fromJson(
      jsonDecode(jsonEncode(progress.toJson())) as Map<String, Object?>,
    );
    expect(again.canTryChest('a', 9), isFalse);
    expect(again.canTryChest('b', 7), isFalse);
    expect(again.canTryChest('b', 8), isTrue);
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
    ).afterAnswer(battle, AnswerResult.hint, 0);
    expect(progress.castle(fractionCastle.id).bestStars, 3);
    expect(progress.gold, 5);
  });

  group('a missed topic', () {
    const start = 100;

    /// Answers one question on [topic] and returns the new progress.
    Progress ask(
      Progress progress,
      int day, {
      required bool right,
      bool practice = false,
    }) {
      final battle = practice
          ? progress.startPractice(fractionCastle, progress.pages.single)
          : progress.startBattle(fractionCastle, day);
      battle.choose(Difficulty.easy);
      if (right) {
        final result = battle.answer(battle.question!.answer);
        return progress.afterAnswer(battle, result, day, practice: practice);
      }
      var now = progress;
      for (var i = 0; i < 2; i++) {
        final q = battle.question!;
        final options = q.arranged
            ? [
                for (final a in q.choices)
                  [a, ...q.choices.where((c) => c != a)].join('|'),
              ]
            : q.choices;
        final result = battle.answer(
          options.firstWhere(
            (c) => c != q.answer && !battle.wrongChoices.contains(c),
          ),
        );
        now = now.afterAnswer(battle, result, day, practice: practice);
      }
      return now;
    }

    test('returns the next day and again two days later', () {
      var now = ask(const Progress(gold: 50), start, right: false);
      final page = now.pages.single;
      expect((page.due, page.lostGold, now.gold), (start + 1, 2, 48));
      expect(now.dueTopics(fractionCastle.id, start), isEmpty);
      expect(now.dueTopics(fractionCastle.id, start + 1), [page.topic]);

      now = ask(now, start + 1, right: true);
      expect(now.pages.single.due, start + 3);
      expect(now.gold, 50);

      // Learned on the second day, and the lost gold comes back.
      now = ask(now, start + 3, right: true);
      expect(now.pages, isEmpty);
      expect(now.gold, 50 + 2 + 2);
    });

    test('is not learned by answering twice on the same day', () {
      var now = ask(const Progress(grade: 5), start, right: false);
      now = ask(now, start + 1, right: true);
      now = ask(now, start + 1, right: true);
      expect(now.pages, hasLength(1));
      expect(now.pages.single.due, start + 3);
    });

    test('gives extra gold when cleared in the library', () {
      var now = ask(
        const Progress(gold: 9, buildings: {Building.library}),
        start,
        right: false,
      );
      now = ask(now, start + 1, right: true, practice: true);
      now = ask(now, start + 3, right: true, practice: true);
      expect(now.pages, isEmpty);
      expect(now.gold, 7 + 2 + 2 + 2 + BattleRules.libraryGold);
      // Practice frees no land.
      expect(now.army, BattleRules.startingArmy);
      expect(now.castle(fractionCastle.id).securedRegions, 0);
    });

    test('survives closing the game', () {
      final before = ask(
        ask(const Progress(grade: 5), start, right: false),
        start + 1,
        right: true,
      );
      final after = Progress.fromJson(
        jsonDecode(jsonEncode(before.toJson())) as Map<String, Object?>,
      );
      expect(after.toJson(), before.toJson());
      expect(after.pages.single.lastRight, start + 1);
    });
  });

  test('buildings cost gold and the barracks open the units', () {
    const poor = Progress(gold: 149);
    expect(poor.canBuild(Building.barracks), isFalse);
    expect(() => poor.build(Building.barracks), throwsStateError);

    final built = const Progress(gold: 160).build(Building.barracks);
    expect(built.gold, 10);
    expect(built.units, {Unit.archer, Unit.shieldBearer});
    expect(built.canBuild(Building.barracks), isFalse);
    expect(Progress.fromJson(built.toJson()).units, built.units);
  });

  test('days follow the calendar on the device', () {
    expect(
      dayNumber(DateTime(2026, 12, 29, 0, 1)) -
          dayNumber(DateTime(2026, 12, 28, 23, 59)),
      1,
    );
  });

  test('a siege is saved after every answer', () {
    var now = const Progress(grade: 5);
    final battle = now.startBattle(fractionCastle, 0);
    for (var i = 0; i < 6; i++) {
      battle.choose(Difficulty.hard);
      now = now.afterAnswer(battle, battle.answer(battle.question!.answer), 0);
    }
    final saved = Progress.fromJson(
      jsonDecode(jsonEncode(now.toJson())) as Map<String, Object?>,
    );
    final later = saved.startBattle(fractionCastle, 1);
    expect(
      (later.steps, later.guardianLeft),
      (battle.steps, battle.guardianLeft),
    );
    expect((later.steps, later.guardianLeft), (1, 7));
  });

  test('games from before the school year was asked were for year five', () {
    Progress read(String json) =>
        Progress.fromJson(jsonDecode(json) as Map<String, Object?>);
    final old = read(
      '{"gold":9,"endingSeen":true,"castles":{"a":{"bestStars":2}}}',
    );
    expect((old.grade, old.gold), (5, 9));
    expect(old.endingsSeen, {5});
    expect(read('{}').grade, isNull);
    expect(read('{"grade":12}').grade, isNull);
    expect(read('{"grade":7}').grade, 7);
  });
}
