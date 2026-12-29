import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';

const _raised = '⁰¹²³⁴⁵⁶⁷⁸⁹';

/// The numeric value of anything a choice may hold: "−3/4", "0,35", "12.500",
/// "2³ × 3", "4,5 × 10⁶", "6√2". Null when it is not a number.
double? value(String text) {
  var product = 1.0;
  for (final part in text.split(' × ')) {
    final m = RegExp(
      '^(−?)([\\d.]*)(?:,(\\d+))?(?:√(\\d+))?(⁻?[$_raised]*)(?:/(\\d+))?\$',
    ).firstMatch(part);
    if (m == null || m[2]!.isEmpty && m[4] == null) return null;
    var v = double.parse(
      '${m[2]!.isEmpty ? 1 : m[2]!.replaceAll('.', '')}.${m[3] ?? 0}',
    );
    if (m[4] case final root?) v *= sqrt(int.parse(root));
    if (m[5]!.isNotEmpty) {
      final digits = m[5]!.replaceAll('⁻', '').split('').map(_raised.indexOf);
      final n = int.parse(digits.join());
      v = pow(v, m[5]!.startsWith('⁻') ? -n : n).toDouble();
    }
    if (m[6] case final bottom?) v /= int.parse(bottom);
    product *= m[1]!.isEmpty ? v : -v;
  }
  return product;
}

/// Signed whole numbers in a text, "12.500" and "−4" included.
List<int> ints(String text) => [
  for (final m in RegExp(r'(?<![\d)x] )−?\d+(?:\.\d{3})*').allMatches(text))
    int.parse(m[0]!.replaceAll('.', '').replaceAll('−', '-')),
];

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);
bool _prime(int n) =>
    n > 1 &&
    [for (var d = 1; d <= n; d++) n % d].where((x) => x == 0).length == 2;

/// "3x + 5", "4(x + 2)" or "5n − 1" at a given x.
double at(String text, int x) {
  final outer = RegExp(r'^(\d+)\((.*)\)$').firstMatch(text);
  if (outer != null) return int.parse(outer[1]!) * at(outer[2]!, x);
  var sum = 0.0;
  for (final m in RegExp(r'([+−]?) ?(\d*)([xn]?)(²?)').allMatches(text)) {
    if (m[2]!.isEmpty && m[3]!.isEmpty) continue;
    var v = m[2]!.isEmpty ? 1.0 : double.parse(m[2]!);
    if (m[3]!.isNotEmpty) v *= m[4]!.isEmpty ? x : x * x;
    sum += m[1] == '−' ? -v : v;
  }
  return sum;
}

/// Recomputes a numeric answer from the text on screen.
double? solve(String id, Question q) {
  final s = q.scene;
  final n = ints(s);
  double f(int a, int b) => a / b;
  switch (id) {
    case 'm6-factor-hard':
      return [for (var d = 1; d <= n[0]; d++) n[0] % d]
          .where((x) => x == 0)
          .length
          .toDouble();
    case 'm6-common-medium':
      return _gcd(n[0], n[1]).toDouble();
    case 'm6-common-hard':
      return n[0] * n[1] / _gcd(n[0], n[1]);
    case 'm6-fraction-easy':
      return f(n[0], n[1]);
    case 'm6-fraction-medium':
      return f(n[0], n[1]) * f(n[2], n[3]);
    case 'm6-fraction-hard':
      return n[0] / f(n[1], n[2]);
    case 'm6-algebra-medium':
      final m = RegExp(r'(\d+)x \+ (\d+).*x = (\d+)').firstMatch(s)!;
      return int.parse(m[1]!) * int.parse(m[3]!) + double.parse(m[2]!);
    case 'm6-shape-easy':
      return 180.0 - n[0] - n[1];
    case 'm6-shape-medium':
      return n[0] * n[1] / (s.contains('üçgen') ? 2 : 1);
    case 'm6-shape-hard':
      return 6.0 * n[0] * (s.contains('derecelik') ? n[1] / 360 : 1);
    case 'm6-data-easy':
      return ([...n]..sort())[2].toDouble();
    case 'm6-data-medium':
      return n.reduce((a, b) => a + b) / 4;
    case 'm6-data-hard':
      return 3.0 * n[0] - n[1] - n[2];
    case 'm7-integer-easy':
      return (n[0] + (s.contains('arttı') ? n[1] : -n[1])).toDouble();
    case 'm7-integer-medium':
      return s.contains('×') ? (n[0] * n[1]).toDouble() : n[0] / n[1];
    case 'm7-integer-hard':
      final m = RegExp(r': (−?\d+) − (\d+) × \((−\d+)\)').firstMatch(s)!;
      int g(int i) => int.parse(m[i]!.replaceAll('−', '-'));
      return (g(1) - g(2) * g(3)).toDouble();
    case 'm7-rational-easy':
      final all = q.choices.map((c) => value(c)!).toList()..sort();
      return q.prompt.contains('küçük') ? all.first : all.last;
    case 'm7-rational-medium':
      return f(n[0], n[1]) + f(n[2], n[3]);
    case 'm7-rational-hard':
      return f(n[0], n[1]) / f(n[2], n[3]);
    case 'm7-ratio-easy':
      return f(n[0], n[1]);
    case 'm7-ratio-medium':
      return n[1] / n[0] * ints(q.prompt).single;
    case 'm7-ratio-hard':
      final parts = n.skip(1).toList();
      return n[0] * parts.reduce(max) / parts.reduce((a, b) => a + b);
    case 'm7-equation-medium' || 'm7-equation-hard':
      final [left, right] = s.split(': ')[1].split(' = ');
      final roots = [
        for (var x = -50; x <= 50; x++)
          if (at(left, x) == at(right, x)) x,
      ];
      return roots.single.toDouble();
    case 'm7-space-easy':
      return n[0] * n[1] * n[2].toDouble();
    case 'm7-space-medium':
      return s.contains('dörtgen') ? n[0] * n[1] / 2 : (n[0] + n[1]) * n[2] / 2;
    case 'm7-space-hard':
      return 3.0 * n[0] * n[0] * n[1] / 360;
    case 'm7-chance-easy':
      return n[0] / (n[0] + n[1]);
    case 'm7-chance-medium':
      return 1 - f(n[0], n[1]);
    case 'm7-chance-hard':
      final v = n.take(4).toList();
      final mean = v.reduce((a, b) => a + b) / 4;
      return v.fold<double>(0, (a, b) => a + (b - mean).abs()) / 4;
    case 'm8-factor-easy':
      return n[0].toDouble();
    case 'm8-factor-medium':
      final g = _gcd(n[0], n[1]);
      return n[0] * n[1] / (g * g);
    case 'm8-factor-hard':
      final rest = n.last;
      final sizes = n.take(n.length - 1);
      return [
        for (var x = 1; x < 400; x++)
          if (sizes.every((k) => k > rest && x % k == rest) && x > rest) x,
      ].first.toDouble();
    case 'm8-power-easy':
      return value(s.split(' ')[2]);
    case 'm8-power-medium':
      final parts = s.split(' ');
      final (a, b) = (value(parts[1])!, value(parts[3])!);
      return parts[2] == '×' ? a * b : a / b;
    case 'm8-power-hard':
      return n[0].toDouble();
    case 'm8-root-easy':
      return sqrt(n[0]);
    case 'm8-root-medium':
      return sqrt(n[0]);
    case 'm8-algebra-hard':
      final m = RegExp(r'(\d+)x − (\d+) < (\d+)').firstMatch(s)!;
      int g(int i) => int.parse(m[i]!);
      return [
        for (var x = 0; x < 100; x++)
          if (g(1) * x - g(2) < g(3)) x,
      ].last.toDouble();
    case 'm8-triangle-easy':
      return f(n[1], n[0]);
    case 'm8-triangle-medium':
      return s.startsWith('Merdivenin')
          ? sqrt(n[0] * n[0] + n[1] * n[1])
          : sqrt(n[0] * n[0] - n[1] * n[1]);
    case 'm8-triangle-hard':
      final ok = [
        for (var x = 1; x < 100; x++)
          if (x < n[0] + n[1] && x > (n[0] - n[1]).abs()) x,
      ];
      return (q.prompt.contains('çok') ? ok.last : ok.first).toDouble();
    case 'm8-chance-easy':
      return (n[0] + n[1] * ints(q.prompt).first).toDouble();
    case 'm8-chance-medium':
      final last = n[1];
      final test = q.prompt.contains('asal')
          ? _prime
          : q.prompt.contains('3’ün')
          ? (int k) => k % 3 == 0
          : q.prompt.contains('4’ün')
          ? (int k) => k % 4 == 0
          : (int k) => sqrt(k) == sqrt(k).floor();
      return [for (var k = 1; k <= last; k++) k].where(test).length / last;
    case 'm8-chance-hard':
      return (n[1] - n[0]).toDouble();
  }
  return null;
}

void main() {
  test('every school year has two maths and two Turkish castles', () {
    for (final grade in Progress.grades) {
      expect(castlesOf(grade).map((c) => c.map).toSet(), {
        'fraction',
        'numbers',
        'words',
        'feelings',
      });
      expect(castlesOf(grade).map((c) => c.name).toSet(), hasLength(4));
    }
  });

  /// Templates whose answers are not plain numbers, checked one by one below.
  const symbolic = {
    'm6-factor-easy', 'm6-factor-medium', 'm6-common-easy', //
    'm6-algebra-easy', 'm6-algebra-hard', 'm7-equation-easy',
    'm8-root-hard', 'm8-algebra-easy', 'm8-algebra-medium',
  };

  for (final castle in castles.where(
    (c) => c.grade > 5 && c.id.startsWith('math'),
  )) {
    for (final t in castle.templates) {
      test('${t.id}: the answer is right and the only right one', () {
        for (var seed = 0; seed < 1500; seed++) {
          final q = t.build(Random(seed));
          final reason = '${q.scene} ${q.prompt} ${q.answer} ${q.choices}';
          bool right(String choice) {
            final n = ints(q.scene);
            switch (t.id) {
              case 'm6-factor-easy':
                return n[0] % int.parse(choice) == 0;
              case 'm6-factor-medium':
                final shown = q.scene.split(' ')[1].replaceAll('▢', choice);
                final k = int.parse(
                  RegExp(r'Sayı (\d+) ile').firstMatch(q.scene)![1]!,
                );
                return int.parse(shown) % k == 0;
              case 'm6-common-easy':
                return _prime(int.parse(choice));
              case 'm6-algebra-easy':
                return [3, 4, 11].every((x) {
                  final (a, b) = (
                    int.parse(RegExp(r'(\d+) katına').firstMatch(q.scene)![1]!),
                    int.parse(
                      RegExp(r'(\d+) (?:asker|altın) ')
                          .allMatches(q.scene)
                          .last[1]!,
                    ),
                  );
                  final expected = q.scene.contains('Önce')
                      ? a * (x + b)
                      : q.scene.contains('harcandı')
                      ? a * x - b
                      : a * x + b;
                  return at(choice, x) == expected;
                });
              case 'm6-algebra-hard':
                return [1, 2, 3, 4].every((k) => at(choice, k) == n[k - 1]);
              case 'm7-equation-easy':
                final m = RegExp(r'\((.*)\) \+ \((.*)\)').firstMatch(q.scene)!;
                return [
                  2,
                  3,
                  7,
                ].every((x) => at(choice, x) == at(m[1]!, x) + at(m[2]!, x));
              case 'm8-root-hard':
                final [a, b] = choice.split(' ile ').map(int.parse).toList();
                return a * a < n[0] && n[0] < b * b;
              case 'm8-algebra-easy':
                final m = RegExp(r'x ([+−]) (\d+) metre').firstMatch(q.scene)!;
                final a = int.parse(m[2]!) * (m[1] == '−' ? -1 : 1);
                return [
                  2,
                  3,
                  7,
                ].every((x) => at(choice, x) == (x + a) * (x + a));
              case 'm8-algebra-medium':
                final m = RegExp(r'^\((.*)\)\((.*)\)$').firstMatch(choice)!;
                final last = int.parse(q.scene.split('− ').last);
                return [
                  2,
                  3,
                  7,
                ].every((x) => at(m[1]!, x) * at(m[2]!, x) == x * x - last);
            }
            final v = value(choice);
            expect(v, isNotNull, reason: reason);
            if (t.id == 'm8-power-hard') {
              final lead = value(choice.split(' × ').first)!;
              if (lead < 1 || lead >= 10) return false;
            }
            final expected = solve(t.id, q)!;
            return (v! - expected).abs() < 1e-9 * max(1, expected.abs());
          }

          expect(symbolic.contains(t.id) || solve(t.id, q) != null, isTrue);
          expect(q.choices.where(right), [q.answer], reason: reason);
        }
      });
    }

    test('${castle.name}: the lock has a single answer', () {
      for (var seed = 0; seed < 400; seed++) {
        final q = castle.riddle(Random(seed));
        expect(q.lock, isTrue);
        expect(int.parse(q.answer), inInclusiveRange(10, 99));
      }
      expect(
        {
          for (var seed = 0; seed < 400; seed++)
            castle.riddle(Random(seed)).answer,
        }.length,
        greaterThanOrEqualTo(5),
      );
    });
  }

  test(
    'Turkish lists have no repeated scenes, choices or answers in scenes',
    () {
      for (final castle in castles.where(
        (c) => c.grade > 5 && c.id.startsWith('turkish'),
      )) {
        for (final t in castle.templates) {
          final seen = <String>{};
          for (var seed = 0; seed < 400; seed++) {
            final q = t.build(Random(seed));
            seen.add(q.scene);
            expect(q.choices.toSet(), hasLength(4));
            expect(
              q.solution.trim(),
              matches(RegExp(r'\.”?$')),
              reason: q.scene,
            );
          }
          expect(seen, hasLength(7), reason: t.id);
        }
      }
    },
  );
}
