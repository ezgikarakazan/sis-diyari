import 'dart:math';

import 'pickers.dart';

/// A sum to do in the head at the shooting range.
typedef Drill = ({String text, String answer, List<String> targets});

/// Four targets, one of them right. The sums grow with the school year.
Drill drillFor(int grade, Random random) {
  int n(int from, int to) => from + random.nextInt(to - from + 1);
  final (String text, int answer, List<int> near) = switch (grade) {
    5 => switch (random.nextInt(3)) {
      0 => _times(n(4, 12), n(3, 9)),
      1 => _over(n(3, 9), n(4, 12)),
      _ => _plus(n(3, 9) * 10 + n(1, 9), n(2, 8) * 10 + n(1, 9)),
    },
    6 => switch (random.nextInt(4)) {
      0 => _times(n(11, 19), n(3, 8)),
      1 => _square(n(4, 12)),
      2 => _order(n(2, 9), n(3, 9), n(2, 9)),
      _ => _over(n(6, 12), n(6, 12)),
    },
    7 => switch (random.nextInt(3)) {
      0 => _signed(n(2, 12), -n(3, 15)),
      1 => _signedTimes(-n(2, 9), random.nextBool() ? n(2, 9) : -n(2, 9)),
      _ => _signed(-n(2, 12), n(3, 15)),
    },
    _ => switch (random.nextInt(4)) {
      0 => _root(n(4, 15)),
      1 => _power(n(2, 3), n(3, 4)),
      2 => _square(n(9, 15)),
      _ => _percent(n(1, 9) * 10, n(2, 9) * 10),
    },
  };
  final wrong = {...near.where((x) => x != answer)};
  for (var step = 1; wrong.length < 3; step++) {
    if (answer + step != answer) wrong.add(answer + step);
    if (grade == 7 || answer - step > 0) wrong.add(answer - step);
  }
  final targets = [answer, ...(wrong.toList()..shuffle(random)).take(3)]
    ..shuffle(random);
  return (
    text: text,
    answer: _write(answer),
    targets: [for (final target in targets) _write(target)],
  );
}

String _write(int n) => n < 0 ? '−${-n}' : '$n';
String _paren(int n) => n < 0 ? '(${_write(n)})' : '$n';

typedef _Sum = (String, int, List<int>);

_Sum _times(int a, int b) =>
    ('$a × $b', a * b, [a * b + a, a * b - b, a * b + 10, a + b]);
_Sum _over(int b, int c) => ('${b * c} ÷ $b', c, [c + 1, c - 1, c + 2, b]);
_Sum _plus(int a, int b) =>
    ('$a + $b', a + b, [a + b + 10, a + b - 10, a + b + 1]);
_Sum _square(int a) =>
    ('$a${power(2)}', a * a, [a * 2, a * a + a, a * a - a, a * a + 1]);
_Sum _order(int a, int b, int c) => (
  '$a + $b × $c',
  a + b * c,
  [(a + b) * c, a + b * c + c, a + b + c, a + b * c - 1],
);
_Sum _signed(int a, int b) =>
    ('${_write(a)} + ${_paren(b)}', a + b, [-(a + b), a - b, b - a]);
_Sum _signedTimes(int a, int b) =>
    ('${_paren(a)} × ${_paren(b)}', a * b, [-a * b, a + b, a * b + a]);
_Sum _root(int a) => ('√${a * a}', a, [a + 1, a - 1, a + 2, a * 2]);
_Sum _power(int a, int e) {
  final value = pow(a, e).toInt();
  return ('$a${power(e)}', value, [a * e, value * a, value + a, value - a]);
}

_Sum _percent(int whole, int share) {
  // Whole hundreds keep the result whole.
  final all = whole * 10;
  final part = all * share ~/ 100;
  return (
    '$all sayısının %$share kadarı',
    part,
    [part + 10, all - part, part * 2, share],
  );
}
