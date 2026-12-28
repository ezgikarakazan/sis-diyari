import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/question.dart';

Battle newBattle({int gold = 0, int seed = 1}) =>
    Battle(castle: fractionCastle, gold: gold, random: Random(seed));

void right(Battle b) => b.answer(b.question!.answer);

void wrong(Battle b) => b.answer(
  b.question!.choices.firstWhere(
    (c) => c != b.question!.answer && !b.wrongChoices.contains(c),
  ),
);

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
}
