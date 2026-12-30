import 'dart:math';

/// Two gears that turn each other, and how often the big one has to turn.
typedef GearTask = ({
  int big,
  int small,
  int turns,
  String text,
  String hint,
  String solution,
});

/// Teeth of the gears there are pictures of.
const gearSizes = [8, 12, 16, 24];

GearTask gearTaskFor(int grade, Random random) {
  while (true) {
    final big = gearSizes[random.nextInt(4)];
    final small = gearSizes[random.nextInt(4)];
    if (big <= small) continue;
    final turns = 1 + random.nextInt(7);
    // The small gear moves as many teeth as the big one.
    if (big * turns % small != 0) continue;
    final other = big * turns ~/ small;
    if (other > 20) continue;
    final teeth = 'Büyük çark $big, küçük çark $small dişli.';
    switch (grade) {
      case 5:
        if (big % small != 0 || turns < 2) continue;
        return (
          big: big,
          small: small,
          turns: turns,
          text:
              '$teeth Küçük çark tam $other tur dönsün. Büyük çarkı kaç tur '
              'çevirelim?',
          hint:
              'Büyük çark 1 tur dönünce küçük çark $big ÷ $small = '
              '${big ~/ small} tur döner.',
          solution: '$other ÷ ${big ~/ small} = $turns tur.',
        );
      case 6:
        final common = big * small ~/ big.gcd(small);
        if (turns != common ~/ big || common == big) continue;
        return (
          big: big,
          small: small,
          turns: turns,
          text:
              '$teeth Kırmızı noktaların ikisi de üstte. En az kaç büyük turdan '
              'sonra yine birlikte üstte olurlar?',
          hint: '$big ve $small sayılarının en küçük ortak katını bul.',
          solution:
              'EKOK($big, $small) = $common. $common ÷ $big = $turns tur.',
        );
      case 7:
        if (turns < 2) continue;
        return (
          big: big,
          small: small,
          turns: turns,
          text:
              '$teeth Küçük çark $other tur dönünce un çıkıyor. Büyük çarkı kaç '
              'tur çevirelim?',
          hint:
              'Dönen diş sayısı eşittir: $other × $small. Bunu $big sayısına '
              'böl.',
          solution: '$other × $small = ${other * small}, ÷ $big = $turns tur.',
        );
      default:
        if (turns < 2) continue;
        final more = other - turns;
        return (
          big: big,
          small: small,
          turns: turns,
          text:
              '$teeth Küçük çark, büyük çarktan $more tur fazla dönsün. Büyük '
              'çarkı kaç tur çevirelim?',
          hint:
              'Büyük çark x tur dönerse küçük çark $big · x ÷ $small tur döner. '
              'Aradaki fark $more.',
          solution:
              '$big · x = $small · (x + $more). Buradan x = $turns çıkar.',
        );
    }
  }
}
