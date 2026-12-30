import 'dart:math';

/// Bread to put on two tables. [first] belongs on the blue one, the rest on
/// the orange one. The rules grow with the school year: a difference, a
/// fraction, a ratio, a percentage.
typedef Sharing = ({
  int total,
  int first,
  String text,
  String hint,
  String solution,
});

Sharing sharingFor(int grade, Random random) {
  int n(int from, int to) => from + random.nextInt(to - from + 1);
  switch (grade) {
    case 5:
      final small = n(3, 9);
      final more = n(2, 6);
      final total = 2 * small + more;
      return (
        total: total,
        first: small + more,
        text:
            '$total ekmeğimiz var. Mavi masaya turuncu masadan $more ekmek '
            'fazla koyalım.',
        hint: 'Önce fazlalığı ayır: $total − $more. Kalanı ikiye böl.',
        solution:
            '($total − $more) ÷ 2 = $small. Turuncuya $small, maviye '
            '${small + more}.',
      );
    case 6:
      final d = [3, 4, 5, 6][random.nextInt(4)];
      var top = n(1, d - 1);
      while (top.gcd(d) != 1) {
        top = n(1, d - 1);
      }
      final part = n(2, max(2, 24 ~/ d));
      final total = d * part;
      return (
        total: total,
        first: top * part,
        text:
            '$total ekmeğimiz var. Bunların $top/$d kadarı mavi masaya, kalanı '
            'turuncu masaya.',
        hint: 'Önce $total sayısının 1/$d kadarını bul.',
        solution:
            '$total ÷ $d = $part, $part × $top = ${top * part}. Maviye '
            '${top * part}, turuncuya ${total - top * part}.',
      );
    case 7:
      var a = n(1, 5);
      var b = n(1, 5);
      while (a == b || a.gcd(b) != 1) {
        a = n(1, 5);
        b = n(1, 5);
      }
      final part = n(2, 24 ~/ (a + b));
      final total = (a + b) * part;
      return (
        total: total,
        first: a * part,
        text:
            '$total ekmeği mavi ve turuncu masaya $a : $b oranında '
            'paylaştıralım.',
        hint: 'Toplam ${a + b} pay var. Bir pay kaç ekmek?',
        solution:
            '$total ÷ ${a + b} = $part. Maviye $a × $part = ${a * part}, '
            'turuncuya ${b * part}.',
      );
    default:
      // The total is a multiple of the denominator of the percentage.
      final (percent, d) = const [
        (20, 5),
        (25, 4),
        (40, 5),
        (60, 5),
        (75, 4),
        (80, 5),
        (30, 10),
        (70, 10),
      ][random.nextInt(8)];
      final total = d * n(2, max(2, 24 ~/ d));
      final first = total * percent ~/ 100;
      return (
        total: total,
        first: first,
        text:
            '$total ekmeğimiz var. %$percent kadarı mavi masaya, kalanı turuncu '
            'masaya.',
        hint: '%$percent, $percent/100 demektir. Kesri sadeleştir.',
        solution:
            '$total × $percent/100 = $first. Maviye $first, turuncuya '
            '${total - first}.',
      );
  }
}
