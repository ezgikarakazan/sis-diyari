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

/// Answers the giant's riddles until it falls.
void defeat(Battle b) {
  while (b.phase != BattlePhase.won) {
    if (b.phase == BattlePhase.choosing) b.openGate();
    right(b);
  }
}

void main() {
  /// Frees the region under attack with first-try answers.
  int freeRegion(Battle b, [Difficulty level = Difficulty.hard]) {
    final region = b.steps;
    var asked = 0;
    while (b.steps == region) {
      b.choose(level);
      right(b);
      asked++;
    }
    return asked;
  }

  test('a region takes five or six medium questions, the last one eight', () {
    final b = newBattle();
    expect(
      [
        for (var i = 0; i < BattleRules.pathLength; i++)
          freeRegion(b, Difficulty.medium),
      ],
      [5, 5, 5, 5, 6, 6, 6, 8],
    );
    expect(b.atGate, isTrue);
    defeat(b);
    expect((b.phase, b.stars), (BattlePhase.won, 3));
  });

  test('easy questions take longer and hard ones are quicker', () {
    expect(freeRegion(newBattle(), Difficulty.easy), 8);
    expect(freeRegion(newBattle()), 4);
  });

  test('a second try clears less fog', () {
    final b = newBattle()..choose(Difficulty.hard);
    wrong(b);
    right(b);
    expect((b.guardianLeft, b.steps), (14, 0));
    b.choose(Difficulty.hard);
    right(b);
    expect(b.guardianLeft, 10);
  });

  test('freeing a region brings gold, soldiers and fresh shields', () {
    final b = newBattle()..choose(Difficulty.easy);
    fail(b);
    expect(b.shields, 2);
    freeRegion(b);
    expect((b.steps, b.shields, b.army), (1, 3, 20));
    expect(b.gold, 4 * 5 + BattleRules.regionGold);
  });

  test('a siege goes on from where it was left', () {
    final b = newBattle();
    freeRegion(b);
    b.choose(Difficulty.medium);
    right(b);
    b.choose(Difficulty.medium);
    fail(b);
    final later = Battle(
      castle: fractionCastle,
      gold: b.gold,
      army: b.army,
      securedRegions: b.securedRegions,
      siege: b.siege,
      random: Random(5),
    );
    expect(
      (later.steps, later.guardianLeft, later.shields),
      (1, b.guardianLeft, 2),
    );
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

  test('a retreat keeps land and gold, but the guardian recovers', () {
    final b = newBattle();
    freeRegion(b);
    b.choose(Difficulty.hard);
    right(b);
    final gold = b.gold;
    for (var i = 0; i < 3; i++) {
      b.choose(Difficulty.easy);
      fail(b);
    }
    expect((b.phase, b.steps, b.gold), (BattlePhase.lost, 1, gold - 6));
    expect((b.siege.regions, b.siege.hits, b.siege.shields), (1, 0, 3));
    b.regroup();
    expect(
      (b.phase, b.shields, b.guardianLeft),
      (BattlePhase.choosing, 3, b.guardian),
    );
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
      freeRegion(b);
    }
    b.openGate();
    fail(b);
    expect((b.atGate, b.phase), (true, BattlePhase.choosing));
    defeat(b);
    expect((b.phase, b.stars), (BattlePhase.won, 3));
  });

  test('many missed questions cost stars, but a win earns one', () {
    for (final (misses, stars) in [(5, 3), (6, 2), (12, 2), (13, 1)]) {
      final b = Battle(
        castle: fractionCastle,
        gold: 0,
        siege: Siege(regions: 8, missed: misses),
        random: Random(1),
      );
      defeat(b);
      expect(b.stars, stars);
    }
  });

  test('each region grows the army, but only once', () {
    final b = newBattle();
    freeRegion(b);
    freeRegion(b);
    expect((b.army, b.securedRegions), (30, 2));

    // The same castle once more, from the start.
    final again = Battle(
      castle: fractionCastle,
      gold: 0,
      army: b.army,
      securedRegions: b.securedRegions,
      random: Random(2),
    );
    freeRegion(again);
    expect(again.army, 30);
    while (!again.atGate) {
      freeRegion(again);
    }
    expect(again.army, 10 + 8 * 10);
    defeat(again);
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

  test('archers remove one wrong choice, once per region', () {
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
      expect((b.guardianLeft, b.gold), (13, 2));
      b.choose(Difficulty.easy);
      expect(b.canUse(Unit.archer), isFalse);
      expect(b.wrongChoices, isEmpty);
    }
    expect(used, greaterThan(20));

    final b = withUnits()..use(Unit.shieldBearer);
    freeRegion(b);
    expect(b.units, Unit.values.toSet());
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

  test('the giant falls after three riddles, and its fog is remembered', () {
    final b = Battle(
      castle: fractionCastle,
      gold: 0,
      siege: const Siege(regions: 8),
      random: Random(1),
    );
    expect((b.guardian, b.guardianLeft), (3, 3));
    b.openGate();
    right(b);
    expect((b.guardianLeft, b.phase, b.gold), (2, BattlePhase.choosing, 0));
    final later = Battle(
      castle: fractionCastle,
      gold: 0,
      siege: b.siege,
      random: Random(2),
    );
    expect(later.guardianLeft, 2);
    defeat(later);
    expect(later.gold, BattleRules.riddleGold);
  });

  test('a rider takes more fog with a right answer', () {
    final b = withUnits()..choose(Difficulty.easy);
    b.use(Unit.rider);
    right(b);
    expect(b.guardianLeft, 15 - 2 - Unit.riderPower);
  });

  test('a healer takes a wrong answer back', () {
    var used = 0;
    for (var seed = 0; seed < 20; seed++) {
      final b = Battle(
        castle: fractionCastle,
        gold: 5,
        units: Unit.values.toSet(),
        random: Random(seed),
      )..choose(Difficulty.easy);
      if (!b.question!.chosen) continue;
      used++;
      expect(b.canUse(Unit.healer), isFalse);
      wrong(b);
      expect(b.gold, 4);
      b.use(Unit.healer);
      expect((b.gold, b.slips, b.hintVisible), (5, 1, true));
      expect(b.wrongChoices, hasLength(1));
      // Another slip is a hint again, not the end.
      wrong(b);
      expect(b.phase, BattlePhase.answering);
      expect(b.shields, 3);
      right(b);
      expect(b.phase, BattlePhase.choosing);
    }
    expect(used, greaterThan(5));
  });

  test('an engineer brings another question', () {
    final b = withUnits()..choose(Difficulty.medium);
    final first = b.question!;
    b.use(Unit.engineer);
    expect(
      '${b.question!.scene}${b.question!.prompt}${b.question!.answer}',
      isNot('${first.scene}${first.prompt}${first.answer}'),
    );
    expect(b.canUse(Unit.engineer), isFalse);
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
