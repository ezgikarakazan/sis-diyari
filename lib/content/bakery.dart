import 'dart:math';

/// A recipe that asks for some flour. The player fills the jar with cups of
/// different sizes. The sums grow with the school year: adding fractions,
/// a part of a recipe, ratios, negative powers.
class Recipe {
  const Recipe({
    required this.text,
    required this.parts,
    required this.amount,
    required this.hint,
    required this.solution,
  });

  final String text;

  /// How many parts a full cup is divided into, eight or six.
  final int parts;

  /// The flour that is needed, in parts.
  final int amount;
  final String hint;
  final String solution;

  /// The jar holds this many full cups.
  static const jarCups = 4;

  /// The cups on the counter, in parts, from full to smallest.
  List<int> get cups => parts == 8 ? const [8, 4, 2, 1] : const [6, 3, 2, 1];

  /// An amount as text: "3/4", "2" or "1 tam 1/2".
  static String write(int n, int d) {
    final g = n.gcd(d);
    final (top, bottom) = (n ~/ g, d ~/ g);
    if (bottom == 1) return '$top';
    if (top < bottom) return '$top/$bottom';
    return '${top ~/ bottom} tam ${top % bottom}/$bottom';
  }

  String get answer => write(amount, parts);
}

/// A recipe for school year [grade]. Numbers are drawn until the cups can
/// measure the result.
Recipe recipeFor(int grade, Random random) {
  while (true) {
    final recipe = switch (grade) {
      5 => _sum(random),
      6 => _part(random),
      7 => _ratio(random),
      _ => _power(random),
    };
    if (recipe != null) return recipe;
  }
}

/// The amount in parts of eight or six, or null when the cups cannot make it.
(int, int)? _measured(int n, int d) {
  if (n <= 0 || n > Recipe.jarCups * d) return null;
  for (final parts in [8, 6]) {
    if (n * parts % d == 0) return (parts, n * parts ~/ d);
  }
  return null;
}

Recipe? _recipe(int n, int d, String text, String hint, String solution) {
  final measured = _measured(n, d);
  return measured == null
      ? null
      : Recipe(
          text: text,
          parts: measured.$1,
          amount: measured.$2,
          hint: hint,
          solution: solution,
        );
}

/// A proper fraction in lowest terms.
(int, int) _fraction(Random random, List<int> bottoms) {
  while (true) {
    final d = bottoms[random.nextInt(bottoms.length)];
    final n = 1 + random.nextInt(d - 1);
    if (n.gcd(d) == 1) return (n, d);
  }
}

Recipe? _sum(Random random) {
  final (a, b) = _fraction(random, [2, 4, 8]);
  switch (random.nextInt(3)) {
    case 0:
      final n = 2 + random.nextInt(3);
      return _recipe(
        n * a,
        b,
        'Bir ekmeğe $a/$b bardak un girer. $n ekmek yapacağız.',
        '$a/$b kesrini $n kez topla.',
        '$n × $a/$b = ${n * a}/$b bardak.',
      );
    case 1:
      final (c, d) = _fraction(random, [2, 4, 8]);
      if (b == d) return null;
      final whole = max(b, d);
      final (x, y) = (a * whole ~/ b, c * whole ~/ d);
      return _recipe(
        x + y,
        whole,
        'Hamura $a/$b bardak, tepsiye serpmek için $c/$d bardak un gerekir.',
        'Paydaları $whole yap, sonra topla.',
        '$x/$whole + $y/$whole = ${x + y}/$whole bardak.',
      );
    default:
      final full = 1 + random.nextInt(3);
      return _recipe(
        full * b - a,
        b,
        'Tarif $full bardak un ister. Kapta $a/$b bardak un var. Kalanını '
            'kavanozda ölçelim.',
        '$full tam, ${full * b}/$b eder. Ondan $a/$b çıkar.',
        '${full * b}/$b − $a/$b = ${full * b - a}/$b bardak.',
      );
  }
}

Recipe? _part(Random random) {
  final (a, b) = _fraction(random, [3, 4, 8]);
  if (random.nextBool()) {
    final (c, d) = _fraction(random, [2, 3, 4]);
    return _recipe(
      a * c,
      b * d,
      'Tarif $a/$b bardak un ister. Biz bu tarifin $c/$d kadarını yapacağız.',
      '$a/$b ile $c/$d kesrini çarp, sonra sadeleştir.',
      '$a/$b × $c/$d = ${a * c}/${b * d} bardak.',
    );
  }
  final n = 2 + random.nextInt(3);
  return _recipe(
    a,
    b * n,
    '$n ekmeğe toplam $a/$b bardak un girer. Biz tek ekmek yapacağız.',
    '$a/$b kesrini $n sayısına böl. Yani 1/$n ile çarp.',
    '$a/$b ÷ $n = $a/${b * n} bardak.',
  );
}

Recipe? _ratio(Random random) {
  final from = 2 + random.nextInt(5);
  final to = 2 + random.nextInt(7);
  final cups = 1 + random.nextInt(4);
  if (from == to || from == cups || cups * to % from == 0) return null;
  return _recipe(
    cups * to,
    from,
    '$from ekmeğe $cups bardak un girer. Aynı oranla $to ekmek yapacağız.',
    'Bir ekmeğe $cups/$from bardak düşer. Bunu $to ile çarp.',
    '$cups/$from × $to = ${cups * to}/$from bardak.',
  );
}

/// Written in words, because the font has no raised minus.
String _minus(int power) => '2 üssü −$power';

Recipe? _power(Random random) {
  final power = 1 + random.nextInt(3);
  final d = 1 << power;
  final n = 2 + random.nextInt(6);
  final small = _minus(power);
  if (random.nextBool()) {
    return _recipe(
      n,
      d,
      'Bir ekmeğe $small bardak un girer. $n ekmek yapacağız.',
      '$small, 1/$d demektir. Bunu $n ile çarp.',
      '$n × 1/$d = $n/$d bardak.',
    );
  }
  final other = 1 + random.nextInt(3);
  if (other == power) return null;
  final second = _minus(other);
  final e = 1 << other;
  final whole = max(d, e);
  final (x, y) = (whole ~/ d, whole ~/ e);
  return _recipe(
    x + y,
    whole,
    'Hamura $small bardak, tepsiye $second bardak '
        'un gerekir.',
    '$small = 1/$d ve $second = 1/$e. '
        'Paydaları eşitle ve topla.',
    '$x/$whole + $y/$whole = ${x + y}/$whole bardak.',
  );
}
