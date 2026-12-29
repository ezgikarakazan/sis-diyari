import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/content/market.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/companion.dart';
import 'package:sis_diyari/domain/farm.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';
import 'package:sis_diyari/domain/rank.dart';

/// Works out the change from the words alone, as a child would.
int solve(String text) {
  final [prices, ...rest] = text.split('. ');
  final each = {
    for (final m in RegExp(
      r'(?:(\d+) )?(\p{L}+) (\d+) altın',
      unicode: true,
    ).allMatches(prices))
      m[2]!: int.parse(m[3]!) / int.parse(m[1] ?? '1'),
  };
  final deal = rest.join('. ');
  final order = deal.split(' alıyor').first;
  var sum = 0.0;
  for (final m in RegExp(r'(\d+) (\p{L}+)', unicode: true).allMatches(order)) {
    sum += int.parse(m[1]!) * each[m[2]]!;
  }
  for (final m in RegExp(r'%(\d+)').allMatches(deal)) {
    sum -= sum * int.parse(m[1]!) / 100;
  }
  final paid = int.parse(RegExp(r'alıyor, (\d+) altın').firstMatch(deal)![1]!);
  final change = paid - sum;
  expect(change, change.roundToDouble(), reason: text);
  return change.round();
}

void main() {
  for (final grade in Progress.grades) {
    test('year $grade: every order adds up', () {
      final random = Random(grade);
      final kinds = <int>{};
      for (var i = 0; i < 3000; i++) {
        final stock = {
          for (final good in Good.values)
            if (random.nextBool()) good: 1 + random.nextInt(6),
        };
        final order = orderFrom(stock, grade, random);
        if (order == null) {
          expect(stock, isEmpty);
          continue;
        }
        expect(solve(order.text), order.change, reason: order.text);
        expect(order.change, greaterThan(0));
        expect(order.solution, endsWith('= ${order.change}.'));
        for (final MapEntry(key: good, value: n) in order.goods.entries) {
          expect(n, inInclusiveRange(1, stock[good]!));
        }
        kinds.add('%'.allMatches(order.text).length);
      }
      expect(kinds, switch (grade) {
        5 || 6 => {0},
        7 => {0, 1},
        _ => {0, 1, 2},
      });
    });
  }

  test('animals eat, give and survive saving', () {
    var farm = const Farm(
      goods: {Good.wheat: 1},
      water: 1,
    ).addAnimal(Animal.chicken).addAnimal(Animal.chicken);
    farm = farm.feed(Animal.chicken, 1000);
    expect(farm.canFeed(Animal.chicken), isFalse);
    farm = farm.refresh(Animal.chicken, 1000);
    expect(farm.pen(Animal.chicken).secondsLeft(1000), 150);
    farm = Farm.fromJson(
      jsonDecode(jsonEncode(farm.toJson())) as Map<String, Object?>,
    );
    expect(() => farm.collect(Animal.chicken, 1149), throwsStateError);
    farm = farm.collect(Animal.chicken, 1150);
    expect(farm.goodsOf(Good.egg), 2);
    expect(farm.pen(Animal.chicken).hungry, isTrue);

    // Wool is not food, and older games kept food as one number.
    expect(const Farm(goods: {Good.wool: 9, Good.egg: 1}).food, 1);
    expect(Farm.fromJson(const {'food': 4}).goodsOf(Good.wheat), 4);
  });

  test('companions help a little and are saved', () {
    var progress = const Progress(grade: 5, gold: 310);
    progress = progress.adopt(Companion.owl).adopt(Companion.fox);
    expect(progress.gold, 10);
    expect(progress.companion, Companion.fox);
    final again = Progress.fromJson(
      jsonDecode(jsonEncode(progress.toJson())) as Map<String, Object?>,
    );
    expect(again.companions, Companion.values.toSet());
    expect(again.companion, Companion.fox);

    int afterSlips(Companion? companion, int slips) {
      final battle = Battle(
        castle: fractionCastle,
        gold: 10,
        companion: companion,
        random: Random(3),
      )..choose(Difficulty.easy);
      final wrong = battle.question!.choices.where(
        (c) => c != battle.question!.answer,
      );
      wrong.take(slips).forEach(battle.answer);
      return battle.gold;
    }

    expect([afterSlips(null, 1), afterSlips(null, 2)], [9, 8]);
    expect(
      [afterSlips(Companion.owl, 1), afterSlips(Companion.owl, 2)],
      [10, 9],
    );
  });

  test('ranks rise with the regions', () {
    expect(Rank.at(0), Rank.soldier);
    expect(Rank.at(4), Rank.corporal);
    expect(Rank.at(5), Rank.sergeant);
    expect(Rank.at(400).next, isNull);
  });
}
