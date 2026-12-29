import 'dart:math';

import '../domain/question.dart';
import 'pickers.dart';

/// Maths castles of year six. Every question is a draft waiting for teacher
/// approval.
final factorCastle = Castle(
  id: 'math6-factor-pass',
  grade: 6,
  map: 'numbers',
  name: 'Çarpan Geçidi',
  region: 'Sayıtaş Dağları',
  unit: 'Sayılar ve Nicelikler',
  before:
      'Geçidin kapıları yalnızca eşit bölünen gruplara açılıyor Komutanım. '
      'Kimse nasıl bölüneceğini hatırlamıyor!',
  after: 'Geçit açıldı Komutanım! Artık herkes hakkını eşit alıyor.',
  templates: const [
    QuestionTemplate(
      id: 'm6-factor-easy',
      topic: _factors,
      difficulty: Difficulty.easy,
      build: _factor,
    ),
    QuestionTemplate(
      id: 'm6-factor-medium',
      topic: _factors,
      difficulty: Difficulty.medium,
      build: _missingDigit,
    ),
    QuestionTemplate(
      id: 'm6-factor-hard',
      topic: _factors,
      difficulty: Difficulty.hard,
      build: _rows,
    ),
    QuestionTemplate(
      id: 'm6-common-easy',
      topic: _common,
      difficulty: Difficulty.easy,
      build: _prime,
    ),
    QuestionTemplate(
      id: 'm6-common-medium',
      topic: _common,
      difficulty: Difficulty.medium,
      build: _ropes,
    ),
    QuestionTemplate(
      id: 'm6-common-hard',
      topic: _common,
      difficulty: Difficulty.hard,
      build: _lanterns,
    ),
    QuestionTemplate(
      id: 'm6-fraction-easy',
      topic: _fractions,
      difficulty: Difficulty.easy,
      build: _decimal,
    ),
    QuestionTemplate(
      id: 'm6-fraction-medium',
      topic: _fractions,
      difficulty: Difficulty.medium,
      build: _partOfPart,
    ),
    QuestionTemplate(
      id: 'm6-fraction-hard',
      topic: _fractions,
      difficulty: Difficulty.hard,
      build: _bags,
    ),
  ],
  riddle: lockRiddle(
    [
      for (final k in [7, 8, 9, 11, 13])
        ('$k sayısının katıyım', (n) => n % k == 0),
    ],
    [
      for (var s = 3; s < 18; s++)
        ('rakamlarımın toplamı $s', (n) => digitSum(n) == s),
    ],
  ),
);

const _factors = 'Çarpanlar ve bölünebilme';
const _common = 'Asal sayılar, ortak bölen ve kat';
const _fractions = 'Kesirlerle işlemler';

Question _factor(Random r) {
  final n = pick(r, [24, 28, 30, 36, 40, 42, 45, 48, 54, 56, 60, 63, 72, 84]);
  final factors = [
    for (var d = 3; d < n; d++)
      if (n % d == 0) d,
  ];
  final others = [
    for (var d = 3; d <= n ~/ 2; d++)
      if (n % d != 0) d,
  ]..shuffle(r);
  final answer = pick(r, factors);
  return numberQuestion(
    r,
    scene: '$n asker, hiç kimse açıkta kalmadan eşit gruplara ayrılacak.',
    prompt: 'Bir grupta kaç asker olabilir?',
    answer: answer,
    traps: others,
    hint: '$n sayısını kalansız bölen şıkkı bul.',
    solution: '$n ÷ $answer = ${n ~/ answer}. Kalan yok.',
    effort: n,
  );
}

Question _missingDigit(Random r) {
  final k = pick(r, [3, 9, 4]);
  while (true) {
    final a = between(r, 1, 9);
    final b = between(r, 0, 9);
    int number(int d) => k == 4 ? a * 100 + b * 10 + d : a * 100 + d * 10 + b;
    final good = [
      for (var d = 0; d < 10; d++)
        if (number(d) % k == 0) d,
    ];
    final bad = [
      for (var d = 0; d < 10; d++)
        if (number(d) % k != 0) d,
    ]..shuffle(r);
    if (good.isEmpty || bad.length < 3) continue;
    final answer = pick(r, good);
    final shown = k == 4 ? '$a$b▢' : '$a▢$b';
    return mathQuestion(
      r,
      scene:
          'Kapıda $shown yazıyor. Sayı $k ile kalansız bölünürse kapı '
          'açılacak.',
      prompt: '▢ yerine hangi rakam gelebilir?',
      answer: '$answer',
      traps: bad.map((d) => '$d'),
      hint: k == 4
          ? 'Bir sayının son iki basamağı 4’ün katıysa sayı 4’e bölünür.'
          : 'Rakamları topla. Toplam $k sayısının katı olmalı.',
      solution: '${number(answer)} ÷ $k = ${number(answer) ~/ k}.',
      effort: k == 4 ? 1 : 0,
    );
  }
}

Question _rows(Random r) {
  final n = pick(r, [12, 16, 18, 20, 24, 28, 30, 32, 36, 40, 45, 48]);
  final factors = [
    for (var d = 1; d <= n; d++)
      if (n % d == 0) d,
  ];
  return numberQuestion(
    r,
    scene:
        '$n okçu, sıralarda eşit sayıda kişi olacak biçimde dizilecek. Tek '
        'sıra da olur, $n sıra da.',
    prompt: 'Kaç farklı sıra sayısı seçilebilir?',
    answer: factors.length,
    traps: [factors.length - 2, factors.length ~/ 2, factors.length + 1],
    hint:
        '$n sayısının bütün çarpanlarını say. 1’i ve sayının kendisini unutma.',
    solution: 'Çarpanlar: ${factors.join(', ')}. Toplam ${factors.length}.',
    effort: factors.length,
  );
}

Question _prime(Random r) {
  final answer = pick(r, [
    for (var n = 11; n < 100; n++)
      if (isPrime(n)) n,
  ]);
  final traps = [
    for (final n in [21, 27, 33, 39, 49, 51, 57, 63, 69, 77, 81, 87, 91, 93]) n,
  ]..shuffle(r);
  return numberQuestion(
    r,
    scene:
        'Kapıdaki dört sayıdan yalnızca biri 1’den ve kendisinden başka '
        'hiçbir sayıya bölünmüyor.',
    prompt: 'Hangisi asal sayıdır?',
    answer: answer,
    traps: traps,
    hint: 'Sayıları 3’e ve 7’ye bölmeyi dene.',
    solution: '$answer asaldır. Ötekiler 3’e ya da 7’ye bölünür.',
    effort: answer,
  );
}

Question _ropes(Random r) {
  final g = pick(r, [4, 6, 8, 9, 12, 14, 15]);
  final (a, b) = pick(r, [(2, 3), (3, 4), (2, 5), (3, 5), (4, 5), (3, 7)]);
  return numberQuestion(
    r,
    scene:
        '${a * g} ve ${b * g} metrelik iki halat, hiç artmadan eşit '
        'uzunlukta parçalara kesilecek.',
    prompt: 'Bir parça en çok kaç metre olabilir?',
    answer: g,
    traps: [
      for (final d in [2, 3])
        if (g % d == 0) g ~/ d,
      g * 2,
      a * b * g,
      g + 1,
    ],
    hint: 'İki sayıyı da kalansız bölen en büyük sayıyı ara.',
    solution: '${a * g} ve ${b * g} sayılarının en büyük ortak böleni $g.',
  );
}

Question _lanterns(Random r) {
  final (a, b) = pick(r, [
    (4, 6), (6, 8), (6, 9), (8, 12), (9, 12), (10, 15), (10, 12), //
    (12, 15), (12, 18), (8, 10), (14, 21), (15, 20),
  ]);
  final answer = lcm(a, b);
  return numberQuestion(
    r,
    scene:
        'Bir kandil $a dakikada bir, öteki $b dakikada bir parlıyor. Şimdi '
        'birlikte parladılar.',
    prompt: 'En erken kaç dakika sonra yine birlikte parlarlar?',
    answer: answer,
    traps: [a * b, a + b, answer * 2, answer ~/ 2],
    hint: '$a ve $b sayılarının katlarını yaz. İlk ortak kat hangisi?',
    solution: '$a ve $b sayılarının en küçük ortak katı $answer.',
  );
}

/// Hundredths written with a comma, without trailing zeros.
String _comma(int hundredths) {
  final rest = '${hundredths % 100}'.padLeft(2, '0');
  final short = rest.replaceFirst(RegExp(r'0+$'), '');
  return '${hundredths ~/ 100}${short.isEmpty ? '' : ',$short'}';
}

Question _decimal(Random r) {
  final bottom = pick(r, [4, 5, 20, 25, 50]);
  var top = between(r, 1, bottom - 1);
  while (gcd(top, bottom) != 1) {
    top = between(r, 1, bottom - 1);
  }
  final value = top * 100 ~/ bottom;
  return mathQuestion(
    r,
    scene:
        'Terazi yalnızca ondalık gösterimi anlıyor. Kefede $top/$bottom '
        'kilo tuz var.',
    prompt: '$top/$bottom hangi ondalık gösterime eşittir?',
    answer: _comma(value),
    traps: [
      '$top,$bottom',
      '0,$bottom',
      _comma(value + 10),
      _comma(value + 5),
      _comma(value + 20),
    ],
    hint: 'Paydayı 100 yapacak biçimde genişlet.',
    solution: '$top/$bottom = $value/100 = ${_comma(value)}.',
    effort: bottom,
  );
}

Question _partOfPart(Random r) {
  while (true) {
    final (b, d) = (between(r, 3, 7), between(r, 3, 7));
    final (a, c) = (between(r, 2, b - 1), between(r, 2, d - 1));
    if (gcd(a * c, b * d) != 1) continue;
    return mathQuestion(
      r,
      scene: 'Bahçenin $a/$b kadarı ekildi. Ekilen yerin $c/$d kadarı buğday.',
      prompt: 'Buğday, bütün bahçenin kaçta kaçıdır?',
      answer: '${a * c}/${b * d}',
      traps: [
        '${a + c}/${b + d}',
        '${a * c}/${b + d}',
        '${a * d}/${b * c}',
        '${a + c}/${b * d}',
        '${a * c + 1}/${b * d}',
      ],
      hint: '“Yarısının üçte biri” derken iki kesri çarparız.',
      solution: '$a/$b × $c/$d = ${a * c}/${b * d}.',
      effort: b * d,
    );
  }
}

Question _bags(Random r) {
  final (a, b) = pick(r, [(1, 2), (1, 3), (2, 3), (1, 4), (3, 4), (2, 5)]);
  final k = between(r, 3, 8);
  final flour = a * k;
  final answer = b * k;
  return numberQuestion(
    r,
    scene: '$flour kilo un, $a/$b kiloluk torbalara doldurulacak.',
    prompt: 'Kaç torba gerekir?',
    answer: answer,
    traps: [k, flour * b, flour + b, answer - a],
    hint: '$flour sayısını $a/$b kesrine böl. Bölmek için ters çevirip çarp.',
    solution: '$flour ÷ $a/$b = $flour × $b/$a = $answer.',
    effort: a,
  );
}

final unknownCastle = Castle(
  id: 'math6-unknown-bridge',
  grade: 6,
  map: 'fraction',
  name: 'Bilinmeyen Köprüsü',
  region: 'Sayıtaş Dağları',
  unit: 'Cebirsel Düşünme, Geometri ve Veri',
  before:
      'Köprünün planındaki sayılar silinmiş Komutanım. Yerlerinde yalnızca '
      'harfler kalmış!',
  after: 'Köprü yeniden ayakta Komutanım! Usta artık harflerden korkmuyor.',
  templates: const [
    QuestionTemplate(
      id: 'm6-algebra-easy',
      topic: _algebra,
      difficulty: Difficulty.easy,
      build: _expression,
    ),
    QuestionTemplate(
      id: 'm6-algebra-medium',
      topic: _algebra,
      difficulty: Difficulty.medium,
      build: _value,
    ),
    QuestionTemplate(
      id: 'm6-algebra-hard',
      topic: _algebra,
      difficulty: Difficulty.hard,
      build: _rule,
    ),
    QuestionTemplate(
      id: 'm6-shape-easy',
      topic: _shapes,
      difficulty: Difficulty.easy,
      build: _thirdAngle,
    ),
    QuestionTemplate(
      id: 'm6-shape-medium',
      topic: _shapes,
      difficulty: Difficulty.medium,
      build: _area,
    ),
    QuestionTemplate(
      id: 'm6-shape-hard',
      topic: _shapes,
      difficulty: Difficulty.hard,
      build: _arc,
    ),
    QuestionTemplate(
      id: 'm6-data-easy',
      topic: _data,
      difficulty: Difficulty.easy,
      build: _median,
    ),
    QuestionTemplate(
      id: 'm6-data-medium',
      topic: _data,
      difficulty: Difficulty.medium,
      build: _mean,
    ),
    QuestionTemplate(
      id: 'm6-data-hard',
      topic: _data,
      difficulty: Difficulty.hard,
      build: _missingScore,
    ),
  ],
  riddle: lockRiddle([
    for (var n = 12; n < 60; n += 3)
      for (final k in [2, 3, 4])
        (
          '$k katımın ${n % 7 + 2} fazlası ${k * n + n % 7 + 2} eder',
          (x) => x == n,
        ),
  ], _digitSums),
);

const _algebra = 'Cebirsel ifadeler ve örüntüler';
const _shapes = 'Açı, alan ve çember';
const _data = 'Veriyi yorumlama';

Question _expression(Random r) {
  final a = between(r, 2, 9);
  var b = between(r, 2, 9);
  if (a == b) b = a == 9 ? 2 : a + 1;
  final (text, answer) = pick(r, [
    (
      'Orduda x asker vardı. Asker sayısı $a katına çıktı, sonra $b asker daha '
          'geldi.',
      '${a}x + $b',
    ),
    (
      'Orduda x asker vardı. Önce $b asker daha geldi, sonra asker sayısı '
          '$a katına çıktı.',
      '$a(x + $b)',
    ),
    (
      'Sandıkta x altın vardı. Altınlar $a katına çıktı, sonra $b altın '
          'harcandı.',
      '${a}x − $b',
    ),
  ]);
  return mathQuestion(
    r,
    scene: text,
    prompt: 'Son durumu hangi ifade anlatır?',
    answer: answer,
    traps: ['${a}x + $b', '$a(x + $b)', '${a}x − $b', 'x + ${a + b}'],
    hint: 'Olayları sırasıyla yaz. Önce hangi işlem yapılıyor?',
    solution: 'İşlemleri sırasıyla yazınca $answer olur.',
    effort: answer.contains('(') ? 1 : 0,
  );
}

Question _value(Random r) {
  final a = between(r, 3, 12);
  final b = between(r, 2, 20);
  final x = between(r, 3, 12);
  final answer = a * x + b;
  return numberQuestion(
    r,
    scene:
        'Kapının şifresi ${a}x + $b işleminin sonucu. Bekçi fısıldıyor: '
        'x = $x.',
    prompt: 'Şifre kaçtır?',
    answer: answer,
    traps: [a * (x + b), a + x + b, a * 10 + x + b, answer + a],
    hint: '${a}x, $a çarpı x demektir.',
    solution: '$a × $x + $b = $answer.',
  );
}

Question _rule(Random r) {
  final step = between(r, 2, 9);
  final base = between(r, 1, 9);
  final terms = [for (var n = 1; n <= 4; n++) step * n + base];
  return mathQuestion(
    r,
    scene: 'Köprünün taşlarında sırasıyla ${terms.join(', ')}, … yazıyor.',
    prompt: 'n. taştaki sayıyı hangi kural verir?',
    answer: '${step}n + $base',
    traps: [
      'n + $step',
      '${step}n + ${terms.first}',
      '${terms.first}n',
      '${step + 1}n + $base',
    ],
    hint: 'Sayılar kaçar artıyor? Kuralı n = 1 için dene.',
    solution:
        'Sayılar $step artıyor. n = 1 için $step + $base = ${terms.first}.',
    effort: step,
  );
}

Question _thirdAngle(Random r) {
  final a = between(r, 5, 14) * 5;
  final b = between(r, 5, 14) * 5 + pick<int>(r, [0, 2, 3]);
  final answer = 180 - a - b;
  return numberQuestion(
    r,
    scene: 'Üçgen biçimli sancağın iki açısı $a° ve $b°.',
    prompt: 'Üçüncü açı kaç derecedir?',
    answer: answer,
    traps: [a + b, 180 - a, (360 - a - b), answer + 10],
    hint: 'Bir üçgenin iç açılarının toplamı 180 derecedir.',
    solution: '180 − $a − $b = $answer.',
    effort: b % 5,
  );
}

Question _area(Random r) {
  final base = between(r, 3, 12) * 2;
  final height = between(r, 5, 15);
  final triangle = r.nextBool();
  final answer = triangle ? base * height ~/ 2 : base * height;
  final shape = triangle ? 'üçgen' : 'paralelkenar';
  return numberQuestion(
    r,
    scene:
        'Tabanı $base metre, bu tabana ait yüksekliği $height metre olan '
        '$shape biçimli bir tarla ekilecek.',
    prompt: 'Tarla kaç metrekaredir?',
    answer: answer,
    traps: [
      triangle ? base * height : base * height ~/ 2,
      2 * (base + height),
      base + height,
    ],
    hint: triangle
        ? 'Üçgen, aynı taban ve yükseklikteki paralelkenarın yarısıdır.'
        : 'Paralelkenarı kesip dikdörtgene çevirebilirsin.',
    solution: triangle
        ? '$base × $height ÷ 2 = $answer.'
        : '$base × $height = $answer.',
    effort: triangle ? 1 : 0,
  );
}

Question _arc(Random r) {
  final radius = between(r, 1, 6) * 6;
  final angle = pick(r, [60, 90, 120, 180, 360]);
  final around = 6 * radius;
  final answer = around * angle ~/ 360;
  return numberQuestion(
    r,
    scene: angle == 360
        ? 'Yuvarlak meydanın yarıçapı $radius metre. Çevresine ip çekilecek. '
              '(π yerine 3 al.)'
        : 'Yarıçapı $radius metre olan yuvarlak surun $angle derecelik '
              'yayı yıkılmış. (π yerine 3 al.)',
    prompt: angle == 360
        ? 'Kaç metre ip gerekir?'
        : 'Kaç metre sur onarılmalı?',
    answer: answer,
    traps: [around, around ~/ 2, 3 * radius * radius, answer + radius],
    hint: angle == 360
        ? 'Çemberin uzunluğu 2 × π × yarıçap.'
        : 'Önce bütün çemberi bul. $angle derece, 360 derecenin kaçta kaçı?',
    solution: angle == 360
        ? '2 × 3 × $radius = $answer.'
        : 'Çember 2 × 3 × $radius = $around metre. '
              '$around × $angle/360 = $answer.',
    effort: angle == 360 ? 0 : 1,
  );
}

Question _median(Random r) {
  final set = <int>{};
  while (set.length < 5) {
    set.add(between(r, 5, 40));
  }
  final shown = set.toList()..shuffle(r);
  final sorted = [...set]..sort();
  return numberQuestion(
    r,
    scene: 'Beş okçunun isabet sayıları: ${shown.join(', ')}.',
    prompt: 'Bu verinin ortancası kaçtır?',
    answer: sorted[2],
    traps: [shown[2], sorted[4] - sorted[0], sorted[3], sorted[1]],
    hint: 'Önce sayıları küçükten büyüğe diz.',
    solution: '${sorted.join(', ')} dizisinin ortasında ${sorted[2]} var.',
  );
}

Question _mean(Random r) {
  final mean = between(r, 8, 30);
  final (a, b) = (between(r, 1, 7), between(r, 1, 7));
  final shown = [mean - a, mean + a - b, mean + b, mean]..shuffle(r);
  final sum = shown.fold<int>(0, (x, y) => x + y);
  return numberQuestion(
    r,
    scene: 'Dört günde kampa sırasıyla ${shown.join(', ')} gönüllü katıldı.',
    prompt: 'Günde ortalama kaç gönüllü katıldı?',
    answer: mean,
    traps: [sum ~/ 3, sum, mean + 2, mean - 2],
    hint: 'Hepsini topla, gün sayısına böl.',
    solution: 'Toplam $sum. $sum ÷ 4 = $mean.',
  );
}

Question _missingScore(Random r) {
  final mean = between(r, 10, 30);
  final (a, b) = (mean - between(r, 1, 8), mean + between(r, -4, 6));
  final answer = 3 * mean - a - b;
  return numberQuestion(
    r,
    scene:
        'Üç bölüğün asker sayılarının ortalaması $mean. İki bölükte $a ve $b '
        'asker var.',
    prompt: 'Üçüncü bölükte kaç asker var?',
    answer: answer,
    traps: [mean, (a + b) ~/ 2, a + b - mean, answer + 3],
    hint: 'Ortalama $mean ise üç bölükte toplam kaç asker var?',
    solution: '3 × $mean = ${3 * mean}. ${3 * mean} − $a − $b = $answer.',
  );
}

final _digitSums = <Clue>[
  for (var s = 3; s < 18; s++)
    ('rakamlarımın toplamı $s', (n) => digitSum(n) == s),
];
