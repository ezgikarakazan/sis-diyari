import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/content/word_castle.dart';
import 'package:sis_diyari/domain/question.dart';

/// Numeric value of a choice: "3/4" -> 0.75, "12" -> 12.
double value(String s) {
  final parts = s.split('/').map(int.parse).toList();
  return parts.length == 1 ? parts[0].toDouble() : parts[0] / parts[1];
}

List<int> numbers(String s) =>
    RegExp(r'\d+').allMatches(s).map((m) => int.parse(m[0]!)).toList();

/// Recomputes the answer from the on-screen text, independently of the generator.
double solve(String id, Question q) {
  final n = numbers(q.scene);
  return switch (id) {
    'amount-easy' => n[0] * n[1] / n[2],
    'amount-medium' => n[0] * (1 - n[1] / n[2]),
    'amount-hard' => n[0] * (1 - n[1] / n[2]) * (1 - n[3] / n[4]),
    'equivalent-easy' => n[1].toDouble(),
    'equivalent-medium' => n[0] * n[2] / n[1],
    'equivalent-hard' => n[0] * (1 - n[1] / n[2]) - n[3],
    'sum-easy' || 'sum-medium' => n[0] / n[1] + n[2] / n[3],
    'sum-hard' => 1 - n[0] / n[1] - n[2] / n[3],
    _ => throw ArgumentError(id),
  };
}

void main() {
  for (final castle in castles) {
    test('${castle.name}: every topic has all three difficulties', () {
      for (final topic in castle.templates.map((t) => t.topic).toSet()) {
        expect(
          castle.templates
              .where((t) => t.topic == topic)
              .map((t) => t.difficulty)
              .toSet(),
          Difficulty.values.toSet(),
        );
      }
    });

    test('${castle.name}: at least 20 different questions per difficulty', () {
      for (final difficulty in Difficulty.values) {
        final seen = {
          for (final t in castle.templates)
            if (t.difficulty == difficulty)
              for (var seed = 0; seed < 400; seed++)
                () {
                  final q = t.build(Random(seed));
                  return '${q.scene}|${q.prompt}|${q.answer}';
                }(),
        };
        expect(seen.length, greaterThanOrEqualTo(20), reason: difficulty.label);
      }
    });
  }

  test('ids are unique', () {
    final ids = [
      for (final castle in castles) ...[
        castle.id,
        for (final t in castle.templates) t.id,
      ],
    ];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('word questions offer four choices of the same casing', () {
    bool capital(String s) => s[0] == s[0].toUpperCase();
    for (final build in [
      for (final t in wordCastle.templates) t.build,
      wordCastle.riddle,
    ]) {
      for (var seed = 0; seed < 400; seed++) {
        final q = build(Random(seed));
        expect(q.choices, hasLength(4));
        // A lone capital would give the answer away.
        expect(q.choices.map(capital).toSet(), hasLength(1), reason: q.scene);
        expect(q.choices.every((c) => c.length <= 30), isTrue);
      }
    }
  });

  for (final t in fractionCastle.templates) {
    test(
      '${t.id}: 1000 samples have one correct choice and a right answer',
      () {
        for (var seed = 0; seed < 1000; seed++) {
          final q = t.build(Random(seed));
          final expected = solve(t.id, q);
          final matching = q.choices
              .where((c) => (value(c) - expected).abs() < 1e-9)
              .toList();
          expect(q.choices, hasLength(4), reason: q.scene);
          expect(matching, [q.answer], reason: '${q.scene} ${q.choices}');
          expect(expected, greaterThan(0));
        }
      },
    );
  }

  test('the gate riddle has a single solution', () {
    for (var seed = 0; seed < 1000; seed++) {
      final q = fractionCastle.riddle(Random(seed));
      final n = numbers(q.scene);
      final solutions = [
        for (var x = 10; x < 100; x++)
          if (x ~/ 10 + x % 10 == n[0] && x - (x % 10 * 10 + x ~/ 10) == n[1])
            '$x',
      ];
      expect(solutions, [q.answer]);
      expect(q.choices, hasLength(4));
    }
  });
}
