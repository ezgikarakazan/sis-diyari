import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/content/number_castle.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/question.dart';

Battle newBattle({int gold = 0, int seed = 1}) =>
    Battle(castle: fractionCastle, gold: gold, random: Random(seed));

/// A wrong answer, whatever the question looks like.
String wrongAnswer(Battle b) {
  final q = b.question!;
  final options = q.arranged
      ? [
          for (final a in q.choices)
            [a, ...q.choices.where((c) => c != a)].join(Question.separator),
        ]
      : q.choices;
  return options.firstWhere(
    (c) => c != q.answer && !b.wrongChoices.contains(c),
  );
}

void right(Battle b) => b.answer(b.question!.answer);

void wrong(Battle b) => b.answer(wrongAnswer(b));

void fail(Battle b) {
  wrong(b);
  wrong(b);
  b.continueAfterSolution();
}

void main() {
  test('the sample battle from the design doc reaches the gate', () {
    final b = newBattle();
    b.choose(Difficulty.easy);
    right(b);
    expect(b.steps, 1);
    b.choose(Difficulty.hard);
    right(b);
    expect(b.steps, 4);
    b.choose(Difficulty.medium);
    wrong(b);
    right(b);
    expect(b.steps, 5);
    b.choose(Difficulty.medium);
    right(b);
    expect(b.steps, 7);
    b.choose(Difficulty.easy);
    right(b);
    expect(b.atGate, isTrue);
    expect(b.gold, 10 + 30 + 20 + 20 + 10 - 1);

    b.openGate();
    right(b);
    expect(b.phase, BattlePhase.won);
    expect(b.stars, 3);
  });

  test('a first mistake costs 1 gold, opens the hint, keeps the shield', () {
    final b = newBattle(gold: 5)..choose(Difficulty.easy);
    wrong(b);
    expect((b.gold, b.shields, b.hintVisible), (4, 3, true));
  });

  test('a second mistake costs 1 gold and 1 shield', () {
    final b = newBattle(gold: 5)..choose(Difficulty.easy);
    wrong(b);
    wrong(b);
    expect((b.gold, b.shields, b.phase), (3, 2, BattlePhase.solution));
  });

  test('gold never drops below zero', () {
    final b = newBattle()..choose(Difficulty.easy);
    wrong(b);
    expect(b.gold, 0);
  });

  test('running out of shields returns to camp and keeps the gold', () {
    final b = newBattle()..choose(Difficulty.hard);
    right(b);
    for (var i = 0; i < 3; i++) {
      b.choose(Difficulty.easy);
      fail(b);
    }
    expect((b.phase, b.gold, b.stars), (BattlePhase.lost, 24, 0));
  });

  test('a missed topic returns three questions later with new numbers', () {
    for (var seed = 0; seed < 200; seed++) {
      final b = newBattle(seed: seed)..choose(Difficulty.easy);
      final topic = b.topic;
      final first = b.question!;
      fail(b);
      for (var i = 0; i < 3; i++) {
        b.choose(Difficulty.easy);
        expect(b.topic, isNot(topic));
        right(b);
      }
      b.choose(Difficulty.easy);
      expect(b.topic, topic);
      expect(
        '${b.question!.scene}${b.question!.prompt}',
        isNot('${first.scene}${first.prompt}'),
      );
    }
  });

  test('failing at the gate brings a new riddle', () {
    final b = newBattle();
    while (!b.atGate) {
      b.choose(Difficulty.hard);
      right(b);
    }
    b.openGate();
    fail(b);
    expect((b.atGate, b.phase), (true, BattlePhase.choosing));
    b.openGate();
    right(b);
    expect((b.phase, b.stars), (BattlePhase.won, 2));
  });

  test('each region grows the army, but only once', () {
    final b = newBattle()..choose(Difficulty.hard);
    right(b);
    expect((b.army, b.securedRegions), (40, 3));

    final again = Battle(
      castle: fractionCastle,
      gold: 0,
      army: b.army,
      securedRegions: b.securedRegions,
      random: Random(2),
    );
    again.choose(Difficulty.medium);
    right(again);
    expect(again.army, 40);
    while (!again.atGate) {
      again.choose(Difficulty.hard);
      right(again);
    }
    expect(again.army, 10 + 8 * 10);
    again.openGate();
    right(again);
    expect((again.army, again.securedRegions), (110, 9));
  });

  test('a wrong answer never costs soldiers', () {
    final b = newBattle()..choose(Difficulty.easy);
    fail(b);
    expect(b.army, 10);
  });

  test('out-of-turn moves are rejected', () {
    final b = newBattle();
    expect(b.openGate, throwsStateError);
    b.choose(Difficulty.easy);
    expect(() => b.choose(Difficulty.easy), throwsStateError);
  });

  Battle withUnits({int seed = 1}) => Battle(
    castle: fractionCastle,
    gold: 0,
    units: Unit.values.toSet(),
    random: Random(seed),
  );

  test('archers remove one wrong choice, once per battle', () {
    var used = 0;
    for (var seed = 0; seed < 40; seed++) {
      final b = withUnits(seed: seed)..choose(Difficulty.easy);
      if (!b.question!.chosen) {
        expect(b.canUse(Unit.archer), isFalse);
        continue;
      }
      b.use(Unit.archer);
      used++;
      expect(b.wrongChoices, hasLength(1));
      expect(b.wrongChoices, isNot(contains(b.question!.answer)));
      expect(b.hintVisible, isFalse);
      expect(() => b.use(Unit.archer), throwsStateError);
      // It does not count as a mistake.
      right(b);
      expect((b.steps, b.gold), (1, 10));
      b.choose(Difficulty.easy);
      expect(b.canUse(Unit.archer), isFalse);
      expect(b.wrongChoices, isEmpty);
    }
    expect(used, greaterThan(20));
  });

  test('archers always leave at least two choices', () {
    for (var seed = 0; seed < 40; seed++) {
      final b = withUnits(seed: seed)..choose(Difficulty.medium);
      if (!b.question!.chosen) continue;
      wrong(b);
      b.use(Unit.archer);
      expect(b.question!.choices.length - b.wrongChoices.length, 2);
    }
  });

  test('the shield bearer adds one shield', () {
    final b = withUnits()..choose(Difficulty.easy);
    b.use(Unit.shieldBearer);
    expect(b.shields, 4);
    fail(b);
    expect((b.shields, b.phase), (3, BattlePhase.choosing));
  });

  test('without barracks no unit can be called', () {
    final b = newBattle()..choose(Difficulty.easy);
    expect(Unit.values.any(b.canUse), isFalse);
  });

  test('topics from earlier days come first', () {
    for (final topic in {for (final t in fractionCastle.templates) t.topic}) {
      for (final difficulty in Difficulty.values) {
        final b = Battle(
          castle: fractionCastle,
          gold: 0,
          dueTopics: [topic],
          random: Random(1),
        )..choose(difficulty);
        expect(b.topic, topic);
      }
    }
  });

  test('good form quietly leads to harder questions', () {
    double average(List<bool> recent) {
      var total = 0;
      for (var seed = 0; seed < 400; seed++) {
        final b = Battle(
          castle: numberCastle,
          gold: 0,
          recent: recent,
          random: Random(seed),
        )..choose(Difficulty.medium);
        total += b.question!.effort;
      }
      return total / 400;
    }

    final struggling = average([false, false, true, false, true]);
    final steady = average([true, false, true, false, true]);
    final strong = average([true, true, true, false, true]);
    expect(steady, greaterThan(struggling));
    expect(strong, greaterThan(steady));
  });

  test('only first tries count towards form', () {
    final b = newBattle()..choose(Difficulty.easy);
    wrong(b);
    right(b);
    b.choose(Difficulty.easy);
    right(b);
    expect(b.recent, [false, true]);
  });
}
