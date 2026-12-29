import 'dart:math';

import '../domain/question.dart';
import 'pickers.dart';

/// Maths castles of year seven. Every question is a draft waiting for teacher
/// approval.
final zeroCastle = Castle(
  id: 'math7-zero-pass',
  grade: 7,
  map: 'numbers',
  name: 'Sıfırın Geçidi',
  region: 'Sayıtaş Dağları',
  unit: 'Sayılar ve Nicelikler',
  before:
      'Sis, sıfırın altını ve üstünü birbirine karıştırdı Komutanım. '
      'Dağın neresi yukarı, belli değil!',
  after: 'Artı da eksi de yerini buldu Komutanım! Geçit yeniden güvende.',
  templates: const [
    QuestionTemplate(
      id: 'm7-integer-easy',
      topic: _integers,
      difficulty: Difficulty.easy,
      build: _temperature,
    ),
    QuestionTemplate(
      id: 'm7-integer-medium',
      topic: _integers,
      difficulty: Difficulty.medium,
      build: _signs,
    ),
    QuestionTemplate(
      id: 'm7-integer-hard',
      topic: _integers,
      difficulty: Difficulty.hard,
      build: _integerOrder,
    ),
    QuestionTemplate(
      id: 'm7-rational-easy',
      topic: _rationals,
      difficulty: Difficulty.easy,
      build: _smallest,
    ),
    QuestionTemplate(
      id: 'm7-rational-medium',
      topic: _rationals,
      difficulty: Difficulty.medium,
      build: _rationalSum,
    ),
    QuestionTemplate(
      id: 'm7-rational-hard',
      topic: _rationals,
      difficulty: Difficulty.hard,
      build: _rationalDivision,
    ),
    QuestionTemplate(
      id: 'm7-ratio-easy',
      topic: _ratios,
      difficulty: Difficulty.easy,
      build: _simpleRatio,
    ),
    QuestionTemplate(
      id: 'm7-ratio-medium',
      topic: _ratios,
      difficulty: Difficulty.medium,
      build: _proportion,
    ),
    QuestionTemplate(
      id: 'm7-ratio-hard',
      topic: _ratios,
      difficulty: Difficulty.hard,
      build: _share,
    ),
  ],
  riddle: lockRiddle([
    for (final (a, b) in [
      (1, 2),
      (2, 3),
      (1, 3),
      (3, 4),
      (2, 1),
      (3, 1),
      (3, 2),
    ])
      (
        'onlar basamağımın birler basamağıma oranı $a/$b',
        (n) => n % 10 > 0 && (n ~/ 10) * b == (n % 10) * a,
      ),
  ], _digitSums),
);

const _integers = 'Tam sayılarla işlemler';
const _rationals = 'Rasyonel sayılar';
const _ratios = 'Oran ve orantı';

final _digitSums = <Clue>[
  for (var s = 3; s < 18; s++)
    ('rakamlarımın toplamı $s', (n) => digitSum(n) == s),
];

/// Negative numbers are bracketed in the middle of an operation.
String _in(int n) => n < 0 ? '(${signed(n)})' : signed(n);

Question _temperature(Random r) {
  final night = -between(r, 2, 15);
  final change = between(r, 3, 20);
  final rise = r.nextBool();
  final answer = rise ? night + change : night - change;
  return signedQuestion(
    r,
    scene:
        'Dağda gece sıcaklık ${signed(night)} dereceydi. Sabaha kadar '
        '$change derece ${rise ? 'arttı' : 'azaldı'}.',
    prompt: 'Sabah sıcaklık kaç derece oldu?',
    answer: answer,
    traps: [-answer, rise ? night - change : night + change, change - night],
    hint:
        'Sayı doğrusunda ${signed(night)} noktasından başla. '
        '${rise ? 'Sağa' : 'Sola'} doğru say.',
    solution:
        '${signed(night)} ${rise ? '+' : '−'} $change = '
        '${signed(answer)}.',
  );
}

Question _signs(Random r) {
  var a = between(r, 2, 12);
  var b = between(r, 2, 9);
  final (left, right) = pick(r, [(-1, 1), (1, -1), (-1, -1)]);
  final divide = r.nextBool();
  if (divide) a *= b;
  a *= left;
  b *= right;
  final answer = divide ? a ~/ b : a * b;
  final sign = divide ? '÷' : '×';
  return signedQuestion(
    r,
    scene: 'Kilitte bir işlem yazıyor: ${_in(a)} $sign ${_in(b)}',
    prompt: 'İşlemin sonucu kaçtır?',
    answer: answer,
    traps: [-answer, a + b, a - b],
    hint: 'İşaretler aynıysa sonuç artı, farklıysa eksi olur.',
    solution: '${_in(a)} $sign ${_in(b)} = ${signed(answer)}.',
  );
}

Question _integerOrder(Random r) {
  final a = between(r, -12, 12);
  final b = between(r, 2, 8);
  final c = -between(r, 2, 8);
  final answer = a - b * c;
  return signedQuestion(
    r,
    scene: 'Kapıda bir işlem yazıyor: ${signed(a)} − $b × ${_in(c)}',
    prompt: 'İşlemin sonucu kaçtır?',
    answer: answer,
    traps: [a + b * c, (a - b) * c, -answer],
    hint: 'Önce çarpma yapılır. Eksi bir sayıyı çıkarmak, eklemektir.',
    solution:
        '$b × ${_in(c)} = ${signed(b * c)}. '
        '${signed(a)} − ${_in(b * c)} = ${signed(answer)}.',
  );
}

Question _smallest(Random r) {
  final values = <double, String>{};
  while (values.length < 4) {
    final bottom = pick(r, [2, 3, 4, 5, 6, 8]);
    final top = between(r, 1, bottom - 1) * (r.nextInt(4) == 0 ? 1 : -1);
    values.putIfAbsent(
      ((top / bottom) * 1000).round() / 1000,
      () => ratio(top, bottom),
    );
  }
  final least = r.nextBool();
  final order = values.keys.toList()..sort();
  final answer = values[least ? order.first : order.last]!;
  return mathQuestion(
    r,
    scene: 'Dört bayrak, üstündeki sayıya göre sayı doğrusuna dikilecek.',
    prompt: 'Hangi sayı en ${least ? 'küçüktür' : 'büyüktür'}?',
    answer: answer,
    traps: values.values,
    hint: 'Eksi sayılarda sıfıra uzak olan daha küçüktür.',
    solution:
        'Sıralama: '
        '${order.map((v) => values[v]).join(' < ')}.',
    effort: least ? 1 : 0,
  );
}

Question _rationalSum(Random r) {
  final b = pick(r, [2, 3, 4, 5]);
  final d = b * pick<int>(r, [2, 3]);
  final a = between(r, 1, b - 1) * (r.nextBool() ? -1 : 1);
  final c = between(r, 1, d - 1) * (a > 0 ? -1 : 1);
  final (top, bottom) = (a * (d ~/ b) + c, d);
  if (top == 0) return _rationalSum(r);
  final right = c < 0 ? '(${signed(c)}/$d)' : '$c/$d';
  return mathQuestion(
    r,
    scene: 'Taş tablette bir işlem var: ${signed(a)}/$b + $right',
    prompt: 'İşlemin sonucu kaçtır?',
    answer: ratio(top, bottom),
    traps: [
      ratio(-top, bottom),
      ratio(a + c == 0 ? 1 : a + c, b + d),
      ratio(a * (d ~/ b) - c, d),
      ratio(top + 1 == 0 ? 2 : top + 1, d),
      ratio(top - 1 == 0 ? -2 : top - 1, d),
      ratio(top + 5, d),
    ],
    hint: 'Önce paydaları $d yap. Sonra payları topla.',
    solution: '${signed(a * (d ~/ b))}/$d + $right = ${ratio(top, bottom)}.',
    effort: d,
  );
}

Question _rationalDivision(Random r) {
  final (b, d) = (between(r, 2, 7), between(r, 2, 7));
  final (a, c) = (-between(r, 1, 6), between(r, 1, 6));
  if (gcd(a, b) != 1 || gcd(c, d) != 1 || b == 1) return _rationalDivision(r);
  final answer = ratio(a * d, b * c);
  return mathQuestion(
    r,
    scene: 'Kapının son kilidi: (${signed(a)}/$b) ÷ $c/$d',
    prompt: 'İşlemin sonucu kaçtır?',
    answer: answer,
    traps: [
      ratio(-a * d, b * c),
      ratio(a * c, b * d),
      ratio(b * c, a * d),
      ratio(-a * c, b * d),
      ratio(a * d - 1, b * c),
      ratio(a * d + b * c + 1, b * c),
    ],
    hint: 'Bölmek için ikinci kesri ters çevirip çarp.',
    solution: '(${signed(a)}/$b) × $d/$c = $answer.',
    effort: b * d,
  );
}

Question _simpleRatio(Random r) {
  final (a, b) = pick(r, [
    (2, 3), (3, 4), (3, 5), (4, 5), (2, 5), (5, 6), (3, 7), (4, 7), //
  ]);
  final k = between(r, 3, 9);
  return mathQuestion(
    r,
    scene: 'Surda ${a * k} okçu ve ${b * k} kalkancı nöbet tutuyor.',
    prompt: 'Okçuların kalkancılara oranı kaçtır?',
    answer: '$a/$b',
    traps: ['$b/$a', '$a/${a + b}', '$b/${a + b}', '${a + 1}/$b'],
    hint: 'Okçu sayısını üste, kalkancı sayısını alta yaz ve sadeleştir.',
    solution: '${a * k}/${b * k} sadeleşince $a/$b olur.',
    effort: k,
  );
}

Question _proportion(Random r) {
  final days = between(r, 2, 6);
  final daily = between(r, 6, 25);
  var later = between(r, 5, 12);
  if (later == days) later++;
  final answer = daily * later;
  return numberQuestion(
    r,
    scene:
        'Kamp $days günde ${days * daily} kilo un tüketiyor. Her gün aynı '
        'miktarda un kullanılıyor.',
    prompt: '$later günde kaç kilo un gerekir?',
    answer: answer,
    traps: [
      days * daily + later,
      days * daily + later - days,
      days * daily * later,
      answer + daily,
    ],
    hint: 'Önce bir günde kaç kilo un gittiğini bul.',
    solution: '${days * daily} ÷ $days = $daily. $daily × $later = $answer.',
  );
}

Question _share(Random r) {
  final parts = pick(r, [
    [2, 3],
    [3, 4],
    [2, 5],
    [3, 5],
    [1, 2, 3],
    [2, 3, 4],
    [1, 3, 5],
    [2, 3, 5],
  ]);
  final k = between(r, 6, 20);
  final sum = parts.fold<int>(0, (a, b) => a + b);
  final answer = parts.last * k;
  return numberQuestion(
    r,
    scene:
        '${sum * k} altın, ${parts.length == 2 ? 'iki' : 'üç'} köye '
        '${parts.join(', ')} sayılarıyla orantılı paylaştırılacak.',
    prompt: 'En çok pay alan köy kaç altın alır?',
    answer: answer,
    traps: [
      parts.first * k,
      sum * k ~/ parts.length,
      sum * k ~/ parts.last,
      answer + k,
    ],
    hint: 'Paylar toplam $sum eder. Bir pay kaç altın?',
    solution: '${sum * k} ÷ $sum = $k. ${parts.last} × $k = $answer.',
    effort: parts.length * 100 + k,
  );
}

final balanceCastle = Castle(
  id: 'math7-balance-bridge',
  grade: 7,
  map: 'fraction',
  name: 'Denge Köprüsü',
  region: 'Sayıtaş Dağları',
  unit: 'Cebirsel Düşünme, Geometri ve Olasılık',
  before:
      'Köprünün iki kefesi eşitlenmeden kimse geçemiyor Komutanım. '
      'Denge ustası eşitliği unutmuş!',
  after: 'İki yan da dengede Komutanım! Köprüden artık herkes geçiyor.',
  templates: const [
    QuestionTemplate(
      id: 'm7-equation-easy',
      topic: _equations,
      difficulty: Difficulty.easy,
      build: _likeTerms,
    ),
    QuestionTemplate(
      id: 'm7-equation-medium',
      topic: _equations,
      difficulty: Difficulty.medium,
      build: _equation,
    ),
    QuestionTemplate(
      id: 'm7-equation-hard',
      topic: _equations,
      difficulty: Difficulty.hard,
      build: _bothSides,
    ),
    QuestionTemplate(
      id: 'm7-space-easy',
      topic: _space,
      difficulty: Difficulty.easy,
      build: _volume,
    ),
    QuestionTemplate(
      id: 'm7-space-medium',
      topic: _space,
      difficulty: Difficulty.medium,
      build: _flatArea,
    ),
    QuestionTemplate(
      id: 'm7-space-hard',
      topic: _space,
      difficulty: Difficulty.hard,
      build: _slice,
    ),
    QuestionTemplate(
      id: 'm7-chance-easy',
      topic: _chance,
      difficulty: Difficulty.easy,
      build: _draw,
    ),
    QuestionTemplate(
      id: 'm7-chance-medium',
      topic: _chance,
      difficulty: Difficulty.medium,
      build: _complement,
    ),
    QuestionTemplate(
      id: 'm7-chance-hard',
      topic: _chance,
      difficulty: Difficulty.hard,
      build: _deviation,
    ),
  ],
  riddle: lockRiddle([
    for (var n = 14; n < 80; n += 5)
      for (final k in [3, 4, 5])
        (
          '$k katımdan ${n % 9 + 4} çıkarırsan '
              '${k * n - n % 9 - 4} kalır',
          (x) => x == n,
        ),
  ], _digitSums),
);

const _equations = 'Cebirsel ifadeler ve denklemler';
const _space = 'Alan ve hacim';
const _chance = 'Olasılık ve veri';

/// "3x + 5", "x − 2" or "4x".
String _line(int a, int b) {
  final x = switch (a) {
    0 => '',
    1 => 'x',
    -1 => '−x',
    _ => '${signed(a)}x',
  };
  if (b == 0) return x.isEmpty ? '0' : x;
  if (x.isEmpty) return signed(b);
  return '$x ${b < 0 ? '−' : '+'} ${b.abs()}';
}

Question _likeTerms(Random r) {
  final (a, c) = (between(r, 2, 8), between(r, 2, 8));
  final b = between(r, 1, 9);
  final d = between(r, 1, 9) * (r.nextBool() ? 1 : -1);
  return mathQuestion(
    r,
    scene:
        'İki sandıktaki altınlar birleştirilecek: '
        '(${_line(a, b)}) + (${_line(c, d)})',
    prompt: 'En sade hâli hangisidir?',
    answer: _line(a + c, b + d),
    traps: [
      _line(a + c, b - d),
      _line(a * c, b + d),
      _line(a + b + c + d, 0),
      _line(a + c, b + d + 1),
      _line(a + c + 1, b + d),
    ],
    hint: 'x’li terimleri kendi arasında, sayıları kendi arasında topla.',
    solution:
        '${a}x + ${c}x = ${a + c}x. Sayılar: '
        '$b ${d < 0 ? '−' : '+'} ${d.abs()} = ${signed(b + d)}.',
    effort: d < 0 ? 1 : 0,
  );
}

Question _equation(Random r) {
  final a = between(r, 2, 9);
  final x = between(r, 2, 15);
  final b = between(r, 2, 20) * (r.nextBool() ? 1 : -1);
  return signedQuestion(
    r,
    scene: 'Terazi dengede: ${_line(a, b)} = ${signed(a * x + b)}',
    prompt: 'x kaçtır?',
    answer: x,
    traps: [a * x, a * x + 2 * b, x + a],
    hint: 'Önce ${b < 0 ? '${-b} ekle' : '$b çıkar'}, sonra $a sayısına böl.',
    solution: '${a}x = ${a * x}, x = $x.',
  );
}

Question _bothSides(Random r) {
  final c = between(r, 1, 5);
  final a = c + between(r, 2, 5);
  final x = between(r, 2, 12);
  final b = -between(r, 1, 15);
  final d = (a - c) * x + b;
  return signedQuestion(
    r,
    scene: 'Terazinin iki kefesinde de x var: ${_line(a, b)} = ${_line(c, d)}',
    prompt: 'x kaçtır?',
    answer: x,
    traps: [(a - c) * x, d + b, x + a - c],
    hint: 'x’leri bir yana, sayıları öteki yana topla.',
    solution: '${_line(a - c, 0)} = ${(a - c) * x}, x = $x.',
  );
}

Question _volume(Random r) {
  final (a, b, c) = (between(r, 2, 9), between(r, 2, 9), between(r, 2, 9));
  final answer = a * b * c;
  return numberQuestion(
    r,
    scene:
        'Dikdörtgenler prizması biçimli su deposunun kenarları $a, $b ve $c '
        'metre.',
    prompt: 'Deponun hacmi kaç metreküptür?',
    answer: answer,
    traps: [2 * (a * b + b * c + a * c), a + b + c, a * b + c, answer + a * b],
    hint: 'Taban alanını bul, yükseklikle çarp.',
    solution: '$a × $b × $c = $answer.',
  );
}

Question _flatArea(Random r) {
  if (r.nextBool()) {
    final (p, q) = (between(r, 3, 12) * 2, between(r, 3, 12) * 2 + 1);
    final answer = p * q ~/ 2;
    return numberQuestion(
      r,
      scene:
          'Eşkenar dörtgen biçimli uçurtmanın köşegenleri $p ve $q '
          'santimetre.',
      prompt: 'Uçurtmanın alanı kaç santimetrekaredir?',
      answer: answer,
      traps: [p * q, 2 * (p + q), p + q, answer + p],
      hint: 'Köşegenlerin çarpımı, alanın iki katıdır.',
      solution: '$p × $q ÷ 2 = $answer.',
      effort: 0,
    );
  }
  final low = between(r, 4, 12);
  final top = low + between(r, 1, 6) * 2;
  final h = between(r, 3, 12);
  final answer = (low + top) * h ~/ 2;
  return numberQuestion(
    r,
    scene:
        'Yamuk biçimli bir tarlanın paralel kenarları $low ve $top metre, '
        'yüksekliği $h metre.',
    prompt: 'Tarla kaç metrekaredir?',
    answer: answer,
    traps: [(low + top) * h, low * h, top * h, low * top],
    hint: 'Paralel kenarları topla, yükseklikle çarp, ikiye böl.',
    solution: '($low + $top) × $h ÷ 2 = $answer.',
    effort: 1,
  );
}

Question _slice(Random r) {
  final radius = between(r, 1, 5) * 2;
  final angle = pick(r, [30, 60, 90, 120, 180]);
  final whole = 3 * radius * radius;
  final answer = whole * angle ~/ 360;
  return numberQuestion(
    r,
    scene:
        'Yarıçapı $radius metre olan daire biçimli bahçenin $angle '
        'derecelik dilimine lale dikilecek. (π yerine 3 al.)',
    prompt: 'Lale dikilecek alan kaç metrekaredir?',
    answer: answer,
    traps: [
      whole,
      6 * radius * angle ~/ 360,
      whole ~/ 2,
      answer + radius,
      answer * 2,
    ],
    hint: 'Dairenin alanı π × r × r. $angle derece, 360’ın kaçta kaçı?',
    solution:
        'Daire 3 × $radius × $radius = $whole. '
        '$whole × $angle/360 = $answer.',
    effort: angle,
  );
}

Question _draw(Random r) {
  final (gold, silver) = (between(r, 2, 9), between(r, 2, 9));
  final total = gold + silver;
  if (gold == silver) return _draw(r);
  return mathQuestion(
    r,
    scene:
        'Torbada $gold altın, $silver gümüş düğme var. Bakmadan bir düğme '
        'çekilecek.',
    prompt: 'Altın düğme çekme olasılığı kaçtır?',
    answer: ratio(gold, total),
    traps: [
      ratio(gold, silver),
      ratio(silver, total),
      ratio(1, total),
      ratio(1, gold),
      ratio(gold + 1, total),
    ],
    hint: 'İstenen durumların sayısını bütün durumların sayısına böl.',
    solution:
        'Toplam $total düğme var. $gold/$total'
        '${gcd(gold, total) > 1 ? ' = ${ratio(gold, total)}' : ''}.',
    effort: gcd(gold, total),
  );
}

Question _complement(Random r) {
  final bottom = pick(r, [5, 7, 8, 9, 10, 12]);
  var top = between(r, 1, bottom - 1);
  while (gcd(top, bottom) != 1 || top * 2 == bottom) {
    top = between(r, 1, bottom - 1);
  }
  return mathQuestion(
    r,
    scene: 'Bekçi, yarın sis çıkma olasılığını $top/$bottom olarak buldu.',
    prompt: 'Yarın sis çıkmama olasılığı kaçtır?',
    answer: '${bottom - top}/$bottom',
    traps: [
      '$top/$bottom',
      '$bottom/$top',
      '1/$bottom',
      '${bottom - top}/${bottom + top}',
      '${bottom - 1}/$bottom',
      '1/2',
    ],
    hint: 'Bir olayın olma ve olmama olasılıkları toplamı 1 eder.',
    solution: '1 − $top/$bottom = ${bottom - top}/$bottom.',
    effort: bottom,
  );
}

Question _deviation(Random r) {
  final mean = between(r, 15, 35);
  final a = between(r, 1, 5);
  final b = a + between(r, 1, 3) * 2;
  final shown = [mean - a, mean + a, mean - b, mean + b]..shuffle(r);
  final answer = (a + b) ~/ 2;
  return numberQuestion(
    r,
    scene:
        'Dört nöbetçinin adım sayıları (bin): ${shown.join(', ')}. '
        'Ortalamaları $mean.',
    prompt: 'Ortalama mutlak sapma kaçtır?',
    answer: answer,
    traps: [2 * b, mean, a + b, b, a],
    hint:
        'Her sayının ortalamaya uzaklığını bul, sonra bunların '
        'ortalamasını al.',
    solution:
        'Uzaklıklar $a, $a, $b, $b. '
        'Ortalamaları ${2 * (a + b)} ÷ 4 = $answer.',
  );
}
