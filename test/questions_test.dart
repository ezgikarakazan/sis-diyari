import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/content/number_castle.dart';
import 'package:sis_diyari/domain/question.dart';

/// Numeric value of a choice: "3/4" -> 0.75, "12.500" -> 12500.
double value(String s) {
  final parts = s.replaceAll('.', '').split('/').map(int.parse).toList();
  return parts.length == 1 ? parts[0].toDouble() : parts[0] / parts[1];
}

List<int> numbers(String s) =>
    RegExp(r'\d+(?:\.\d{3})*')
        .allMatches(s)
        .map((m) => int.parse(m[0]!.replaceAll('.', '')))
        .toList();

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
    'large-easy' => () {
      final digit = numbers(q.prompt).single;
      final digits = '${n[0]}'.split('').reversed.map(int.parse).toList();
      expect(digits.where((d) => d == digit), hasLength(1));
      return digit * pow(10, digits.indexOf(digit)).toDouble();
    }(),
    'large-medium' => () {
      final step = q.scene.contains('binliğe') ? 1000 : 100;
      expect(n[0] % step, isNot(step ~/ 2));
      return (n[0] / step).round() * step.toDouble();
    }(),
    'large-hard' => () {
      final made = [
        for (var x = 1000; x < 10000; x++)
          if (('$x'.split('')..sort()).join() ==
              ([for (final d in n) '$d']..sort()).join())
            x,
      ];
      return (q.prompt.contains('büyük') ? made.last : made.first).toDouble();
    }(),
    'operation-easy' => (n[0] - n[1]).toDouble(),
    'operation-medium' => (n[0] * n[1]).toDouble(),
    'operation-hard' => (n[0] / n[1]).ceilToDouble(),
    'pattern-easy' => () {
      expect({for (var i = 1; i < 4; i++) n[i] - n[i - 1]}, hasLength(1));
      return (2 * n[3] - n[2]).toDouble();
    }(),
    'pattern-medium' => () {
      expect(q.scene, matches(RegExp(r': \d+ [+−] \d+ × \d+$')));
      final product = n[1] * n[2];
      return (q.scene.contains('−') ? n[0] - product : n[0] + product)
          .toDouble();
    }(),
    'pattern-hard' => (n[0] * (n[1] + n[2]) - n[3]).toDouble(),
    _ => throw ArgumentError(id),
  };
}

/// Every castle with questions of its own.
final all = [...castles, ...laterCastles];

void main() {
  for (final castle in all) {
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
      for (final castle in all) ...[
        castle.id,
        for (final t in castle.templates) t.id,
      ],
    ];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('choices are four, short and of the same casing', () {
    bool capital(String s) => s[0] == s[0].toUpperCase();
    for (final castle in all) {
      for (final (id, build) in [
        for (final t in castle.templates) (t.id, t.build),
        ('riddle', castle.riddle),
      ]) {
        for (var seed = 0; seed < 300; seed++) {
          final q = build(Random(seed));
          expect(q.choices.where((c) => c.length > 34), isEmpty);
          if (q.arranged) continue;
          expect(q.choices, hasLength(4));
          // A lone capital would give the answer away.
          // Spelling questions are sometimes about that very capital.
          if (!castle.id.startsWith('math') && !id.contains('-write-')) {
            expect(
              q.choices.map(capital).toSet(),
              hasLength(1),
              reason: q.scene,
            );
          }
        }
      }
    }
  });

  test('at least 60 different questions per castle', () {
    for (final castle in all) {
      final seen = {
        for (final t in castle.templates)
          for (var seed = 0; seed < 300; seed++)
            () {
              final q = t.build(Random(seed));
              return '${q.scene}|${q.prompt}|${q.answer}';
            }(),
      };
      expect(seen.length, greaterThanOrEqualTo(60), reason: castle.name);
    }
  });

  /// Every arranged question from every castle.
  Iterable<(String, Question)> arranged() sync* {
    for (final castle in all) {
      for (final t in castle.templates) {
        for (var seed = 0; seed < 500; seed++) {
          final q = t.build(Random(seed));
          if (q.arranged) yield (t.id, q);
        }
      }
    }
  }

  test('arranged questions fit the screen and have one right order', () {
    for (final (id, q) in arranged()) {
      expect(q.slots.length, inInclusiveRange(3, 4), reason: id);
      expect(q.choices, hasLength(q.slots.length));
      expect(q.choices.every((c) => c.length <= 18), isTrue, reason: id);
      expect(q.answer.split(Question.separator).toSet(), q.choices.toSet());
    }
  });

  test('arranged answers are right', () {
    // The Turkish alphabet, for the dictionary questions.
    const alphabet = 'abcçdefgğhıijklmnoöprsştuüvyz';
    int compare(String a, String b) {
      for (var i = 0; i < min(a.length, b.length); i++) {
        final order = alphabet.indexOf(a[i]) - alphabet.indexOf(b[i]);
        if (order != 0) return order;
      }
      return a.length - b.length;
    }

    final checked = <String>{};
    for (final (id, q) in arranged()) {
      final pieces = q.answer.split(Question.separator);
      switch (id) {
        case 'equivalent-match':
          for (final (i, piece) in pieces.indexed) {
            expect(value(piece), closeTo(value(q.slots[i]), 1e-9));
          }
          expect(pieces.map(value).toSet(), hasLength(pieces.length));
        case 'equivalent-order' || 'large-order':
          final values = pieces.map(value).toList();
          for (var i = 1; i < values.length; i++) {
            expect(values[i], greaterThan(values[i - 1]));
          }
        case 'operation-match':
          for (final (i, piece) in pieces.indexed) {
            final [a, b] = numbers(q.slots[i]);
            expect(value(piece), a * b);
          }
        case 'spelling-order':
          expect([...pieces]..sort(compare), pieces);
        default:
          continue;
      }
      checked.add(id);
    }
    expect(checked, hasLength(5));
  });

  for (final t in [
    ...fractionCastle.templates,
    ...numberCastle.templates,
  ].where((t) => t.build(Random(0)).chosen)) {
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

  test('a part of the road that was travelled takes the object suffix', () {
    final random = Random(1);
    final suffix = RegExp(r'\d+/\d+’(\S+)');
    for (final id in ['sum-medium', 'sum-hard']) {
      final template = fractionCastle.templates.firstWhere((t) => t.id == id);
      for (var i = 0; i < 200; i++) {
        final scene = template.build(random).scene;
        final found = [for (final m in suffix.allMatches(scene)) m[1]!];
        expect(found, hasLength(2), reason: scene);
        for (final ending in found) {
          expect(ending, matches(r'^s?(ini|ını|unu|ünü)$'), reason: scene);
        }
      }
    }
  });

  test('the fraction gate has a single solution', () {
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

  test('the number gate has a single solution', () {
    for (var seed = 0; seed < 1000; seed++) {
      final q = numberCastle.riddle(Random(seed));
      final n = numbers(q.scene);
      final solutions = [
        for (var x = 10; x < 100; x++)
          if (x % n[0] == 0 && x ~/ 10 + x % 10 == n[1]) '$x',
      ];
      expect(solutions, [q.answer]);
    }
  });
}
