import 'dart:math';

import '../domain/farm.dart';

/// What a customer wants, what it costs and what they pay with. The sums grow
/// with the school year: two products, ratios, one discount, two discounts.
class Order {
  const Order({
    required this.goods,
    required this.text,
    required this.price,
    required this.paid,
    required this.hint,
    required this.solution,
  });

  final Map<Good, int> goods;
  final String text;

  /// What the customer has to pay in the end.
  final int price;
  final int paid;
  final String hint;
  final String solution;

  int get change => paid - price;

  static const notes = [10, 20, 50, 100, 200];
}

/// An order that can be filled from [stock], or null when nothing is left.
Order? orderFrom(Map<Good, int> stock, int grade, Random random) {
  final ready = [
    for (final good in Good.values)
      if ((stock[good] ?? 0) > 0) good,
  ]..shuffle(random);
  if (ready.isEmpty) return null;
  final goods = {
    for (final good in ready.take(grade >= 7 ? 2 : 1 + random.nextInt(2)))
      good: 1 + random.nextInt(min(4, stock[good]!)),
  };
  final list = [
    for (final MapEntry(key: good, value: n) in goods.entries)
      '$n ${good.label.toLowerCase()}',
  ].join(' ve ');
  final prices = [for (final good in goods.keys) _priced(good, grade, random)]
      .join(', ');
  final sum = [
    for (final MapEntry(key: good, value: n) in goods.entries) n * good.price,
  ].fold(0, (a, b) => a + b);
  final steps = [
    for (final MapEntry(key: good, value: n) in goods.entries)
      '$n × ${good.price}',
  ].join(' + ');

  // Only discounts that leave whole coins.
  final cuts = [
    if (grade >= 7)
      for (final cut in [10, 20, 25, 50])
        if (sum * cut % 100 == 0) cut,
  ];
  final cut = cuts.isEmpty ? 0 : cuts[random.nextInt(cuts.length)];
  final once = sum - sum * cut ~/ 100;
  final seconds = [
    if (grade >= 8 && cut > 0)
      for (final more in [10, 20, 50])
        if (once * more % 100 == 0) more,
  ];
  final more = seconds.isEmpty ? 0 : seconds[random.nextInt(seconds.length)];
  final price = once - once * more ~/ 100;

  final fits = [
    for (final note in Order.notes)
      if (note > price) note,
  ];
  // The smallest note, or now and then the next one.
  final paid = fits[random.nextInt(3) == 0 ? 1 : 0];
  return Order(
    goods: goods,
    price: price,
    paid: paid,
    text:
        'Fiyatlar: $prices. Müşteri $list alıyor, $paid altın veriyor.'
        '${cut == 0
            ? ''
            : more == 0
            ? ' Bugün %$cut indirim var.'
            : ' Önce %$cut, kalan fiyata da %$more indirim var.'}',
    hint: cut == 0
        ? 'Önce ürünlerin toplamını bul, sonra $paid altından çıkar.'
        : 'Önce toplamı bul, sonra indirimi düş. Kalanı $paid altından çıkar.',
    solution:
        '$steps = $sum altın.'
        '${cut == 0 ? '' : ' %$cut indirimle $once altın.'}'
        '${more == 0 ? '' : ' %$more indirimle $price altın.'}'
        ' $paid − $price = ${paid - price}.',
  );
}

/// The price of a product. In year 6 it is given for several at once.
String _priced(Good good, int grade, Random random) {
  final name = good.label.toLowerCase();
  if (grade != 6) return '$name ${good.price} altın';
  final n = 2 + random.nextInt(3);
  return '$n $name ${n * good.price} altın';
}
