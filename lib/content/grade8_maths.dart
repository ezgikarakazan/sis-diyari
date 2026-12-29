import 'dart:math';

import '../domain/question.dart';
import 'pickers.dart';

/// Maths castles of year eight. Every question is a draft waiting for teacher
/// approval.
final powerCastle = Castle(
  id: 'math8-power-pass',
  grade: 8,
  map: 'numbers',
  name: 'Kuvvet Geçidi',
  region: 'Sayıtaş Dağları',
  unit: 'Sayılar ve İşlemler',
  before:
      'Geçidin kapılarında üsler ve kökler var Komutanım. Sis hepsini '
      'birbirine karıştırdı!',
  after: 'Üsler de kökler de çözüldü Komutanım! Geçidin gücü geri geldi.',
  templates: const [
    QuestionTemplate(
      id: 'm8-factor-easy',
      topic: _factors,
      difficulty: Difficulty.easy,
      build: _primeFactors,
    ),
    QuestionTemplate(
      id: 'm8-factor-medium',
      topic: _factors,
      difficulty: Difficulty.medium,
      build: _tiles,
    ),
    QuestionTemplate(
      id: 'm8-factor-hard',
      topic: _factors,
      difficulty: Difficulty.hard,
      build: _leftOver,
    ),
    QuestionTemplate(
      id: 'm8-power-easy',
      topic: _powers,
      difficulty: Difficulty.easy,
      build: _powerValue,
    ),
    QuestionTemplate(
      id: 'm8-power-medium',
      topic: _powers,
      difficulty: Difficulty.medium,
      build: _powerRules,
    ),
    QuestionTemplate(
      id: 'm8-power-hard',
      topic: _powers,
      difficulty: Difficulty.hard,
      build: _scientific,
    ),
    QuestionTemplate(
      id: 'm8-root-easy',
      topic: _roots,
      difficulty: Difficulty.easy,
      build: _squareSide,
    ),
    QuestionTemplate(
      id: 'm8-root-medium',
      topic: _roots,
      difficulty: Difficulty.medium,
      build: _outOfRoot,
    ),
    QuestionTemplate(
      id: 'm8-root-hard',
      topic: _roots,
      difficulty: Difficulty.hard,
      build: _between,
    ),
  ],
  riddle: lockRiddle(
    [
      ('ben bir tam kareyim', (n) => sqrt(n).floor() * sqrt(n).floor() == n),
      ('ben asal bir sayıyım', isPrime),
      ('ben 2’nin bir kuvvetiyim', (n) => [16, 32, 64].contains(n)),
      ('ben 3’ün bir kuvvetiyim', (n) => [27, 81].contains(n)),
    ],
    [
      ..._digitSums,
      for (var s = 3; s < 18; s++)
        for (var d = 1; d < 6; d++)
          (
            'rakamlarımın toplamı $s, farkı $d ve onlar basamağım daha büyük',
            (n) => digitSum(n) == s && n ~/ 10 - n % 10 == d,
          ),
    ],
  ),
);

const _factors = 'Çarpanlar ve katlar';
const _powers = 'Üslü ifadeler';
const _roots = 'Kareköklü ifadeler';

final _digitSums = <Clue>[
  for (var s = 3; s < 18; s++)
    ('rakamlarımın toplamı $s', (n) => digitSum(n) == s),
];

String _product(int a, int i, int b, int j) {
  String part(int base, int n) => n == 1 ? '$base' : '$base${power(n)}';
  return '${part(a, i)} × ${part(b, j)}';
}

Question _primeFactors(Random r) {
  final (a, b) = pick(r, [(2, 3), (2, 5), (3, 5), (2, 7)]);
  final i = between(r, 1, a == 2 ? 4 : 2);
  final j = between(r, 1, 2);
  final n = pow(a, i).toInt() * pow(b, j).toInt();
  return mathQuestion(
    r,
    scene: 'Kapıdaki $n sayısı asal parçalarına ayrılacak.',
    prompt: '$n hangi çarpıma eşittir?',
    answer: _product(a, i, b, j),
    traps: [
      _product(a, j == i ? i + 1 : j, b, j == i ? j : i),
      _product(a, i + 1, b, j),
      _product(a, i, b, j + 1),
      _product(a, i + 1, b, j + 1),
    ],
    hint: '$n sayısını $a sayısına bölebildiğin kadar böl.',
    solution: '$n = ${_product(a, i, b, j)}.',
    effort: n,
  );
}

Question _tiles(Random r) {
  final g = pick(r, [6, 8, 9, 12, 15, 16, 18, 20]);
  final (a, b) = pick(r, [(2, 3), (3, 4), (2, 5), (3, 5), (4, 5), (4, 7)]);
  final answer = a * b;
  return numberQuestion(
    r,
    scene:
        'Kenarları ${a * g} ve ${b * g} metre olan avlu, en büyük eş kare '
        'taşlarla boşluksuz döşenecek.',
    prompt: 'Kaç taş gerekir?',
    answer: answer,
    traps: [g, a + b, answer * 2, answer * g],
    hint: 'Taşın kenarı, iki uzunluğun en büyük ortak bölenidir.',
    solution:
        'Taşın kenarı $g metre. ${a * g} ÷ $g = $a, ${b * g} ÷ $g = $b. '
        '$a × $b = $answer.',
    effort: g,
  );
}

Question _leftOver(Random r) {
  final sizes = pick(r, [
    [4, 6],
    [6, 8],
    [6, 9],
    [8, 12],
    [10, 15],
    [3, 4, 6],
    [4, 6, 9],
    [5, 6, 10],
  ]);
  final common = sizes.reduce(lcm);
  final rest = between(r, 1, sizes.first - 1);
  final answer = common + rest;
  return numberQuestion(
    r,
    scene:
        'Askerler ${sizes.map(_byThe).join(', ')} sayılınca her seferinde '
        '$rest asker artıyor.',
    prompt: 'Bu bölükte en az kaç asker vardır?',
    answer: answer,
    traps: [
      common,
      common - rest,
      sizes.fold<int>(rest, (a, b) => a + b),
      answer + common,
    ],
    hint: 'Önce sayıların en küçük ortak katını bul. Artanları unutma.',
    solution: 'En küçük ortak kat $common. $common + $rest = $answer.',
  );
}

/// Counting in groups: "4’erli", "6’şarlı".
String _byThe(int n) => switch (n) {
  6 => '6’şarlı',
  12 => '12’şerli',
  9 || 10 => '$n’arlı',
  _ => '$n’erli',
};

Question _powerValue(Random r) {
  if (r.nextBool()) {
    final a = between(r, 2, 5);
    final n = between(r, 2, a == 2 ? 5 : 3);
    final value = pow(a, n).toInt();
    return mathQuestion(
      r,
      scene: 'Kapının üstünde $a${power(-n)} yazıyor.',
      prompt: 'Bu sayının değeri kaçtır?',
      answer: '1/$value',
      traps: ['−$value', '−${a * n}', '1/${a * n}', '$value', '−1/$value'],
      hint: 'Üs eksiyse sayı ters çevrilir. Sonuç eksi olmaz.',
      solution: '$a${power(-n)} = 1/$a${power(n)} = 1/$value.',
      effort: 1,
    );
  }
  final a = between(r, 2, 6);
  final n = between(r, 3, a < 4 ? 5 : 3);
  final value = pow(a, n).toInt();
  return numberQuestion(
    r,
    scene: 'Kapının üstünde $a${power(n)} yazıyor.',
    prompt: 'Bu sayının değeri kaçtır?',
    answer: value,
    traps: [a * n, value ~/ a, a + n, value + a],
    hint: '$n tane $a yaz ve hepsini birbiriyle çarp.',
    solution: '${List.filled(n, a).join(' × ')} = $value.',
    effort: 0,
  );
}

Question _powerRules(Random r) {
  final a = pick(r, [2, 3, 5, 7, 10]);
  final m = between(r, 3, 9);
  final n = between(r, 2, 6) * (r.nextInt(3) == 0 ? -1 : 1);
  final multiply = r.nextBool();
  final exponent = multiply ? m + n : m - n;
  if (exponent == 0 || exponent == 1 || m == n) return _powerRules(r);
  String p(int k) => '$a${power(k)}';
  return mathQuestion(
    r,
    scene: 'Kilitte ${p(m)} ${multiply ? '×' : '÷'} ${p(n)} yazıyor.',
    prompt: 'Bu işlem hangisine eşittir?',
    answer: p(exponent),
    traps: [
      p(m * n),
      p(multiply ? m - n : m + n),
      '${multiply ? a * a : 1}${power(exponent)}',
      p(exponent + 1),
      p(exponent + 2),
    ],
    hint:
        'Tabanlar aynı. ${multiply ? 'Çarpmada üsler toplanır' : 'Bölmede '
                  'üsler çıkarılır'}.',
    solution:
        '${signed(m)} ${multiply ? '+' : '−'} '
        '${n < 0 ? '(${signed(n)})' : n} = ${signed(exponent)}. '
        'Sonuç ${p(exponent)}.',
    effort: n < 0 ? 1 : 0,
  );
}

Question _scientific(Random r) {
  final first = between(r, 1, 9);
  final second = between(r, 1, 9);
  final n = between(r, 5, 8);
  final number = (first * 10 + second) * pow(10, n - 1).toInt();
  String form(String lead, int k) => '$lead × 10${power(k)}';
  return mathQuestion(
    r,
    scene:
        'Gökbilimci, kuyruklu yıldızın uzaklığını yazdı: '
        '${grouped(number)} km.',
    prompt: 'Bu sayının bilimsel gösterimi hangisidir?',
    answer: form('$first,$second', n),
    traps: [
      form('$first$second', n - 1),
      form('$first,$second', n - 1),
      form('0,$first$second', n + 1),
    ],
    hint: 'Bilimsel gösterimde ilk çarpan 1 ile 10 arasındadır.',
    solution: 'Virgül $n basamak kayar: ${form('$first,$second', n)}.',
    effort: n,
  );
}

Question _squareSide(Random r) {
  final side = between(r, 6, 20);
  final area = side * side;
  return numberQuestion(
    r,
    scene: 'Kare biçimli talim alanı $area metrekare.',
    prompt: 'Alanın bir kenarı kaç metredir?',
    answer: side,
    traps: [
      if (area % 4 == 0) area ~/ 4,
      if (area.isEven) area ~/ 2,
      side + 1,
      side - 1,
      side + 2,
    ],
    hint: 'Hangi sayı kendisiyle çarpılınca $area eder?',
    solution: '√$area = $side.',
  );
}

Question _outOfRoot(Random r) {
  final a = between(r, 2, 9);
  final b = pick(r, [2, 3, 5, 6, 7]);
  final n = a * a * b;
  return mathQuestion(
    r,
    scene: 'Taş ustası √$n sayısını a√b biçiminde yazmak istiyor.',
    prompt: '√$n hangisine eşittir?',
    answer: '$a√$b',
    traps: ['${a * a}√$b', '$b√$a', '$a√${b + 1}', '${a + 1}√$b', '${a * b}√2'],
    hint: '$n sayısının içindeki en büyük tam kareyi bul.',
    solution: '$n = ${a * a} × $b. √${a * a} = $a olduğundan $a√$b.',
    effort: n,
  );
}

Question _between(Random r) {
  final low = between(r, 4, 14);
  final n = low * low + between(r, 2, 2 * low - 1);
  String pair(int k) => '$k ile ${k + 1}';
  return mathQuestion(
    r,
    scene:
        'Ölçü ipinin boyu √$n metre. İpin ucu iki kazığın arasına denk '
        'geliyor.',
    prompt: '√$n hangi iki tam sayının arasındadır?',
    answer: pair(low),
    traps: [pair(low + 1), pair(low - 1), pair(n ~/ 2), pair(low + 2)],
    hint: '$n sayısına en yakın tam kareleri bul.',
    solution: '${low * low} < $n < ${(low + 1) * (low + 1)}.',
    effort: n,
  );
}

final slopeCastle = Castle(
  id: 'math8-slope-bridge',
  grade: 8,
  map: 'fraction',
  name: 'Eğim Köprüsü',
  region: 'Sayıtaş Dağları',
  unit: 'Cebir, Geometri ve Olasılık',
  before:
      'Köprünün rampası eğilmiş Komutanım. Usta ne eğimi ne de uzunluğu '
      'hesaplayabiliyor!',
  after: 'Rampa tam ölçüsünde Komutanım! Köprü bir daha sallanmaz.',
  templates: const [
    QuestionTemplate(
      id: 'm8-algebra-easy',
      topic: _algebra,
      difficulty: Difficulty.easy,
      build: _expand,
    ),
    QuestionTemplate(
      id: 'm8-algebra-medium',
      topic: _algebra,
      difficulty: Difficulty.medium,
      build: _factorise,
    ),
    QuestionTemplate(
      id: 'm8-algebra-hard',
      topic: _algebra,
      difficulty: Difficulty.hard,
      build: _inequality,
    ),
    QuestionTemplate(
      id: 'm8-triangle-easy',
      topic: _triangles,
      difficulty: Difficulty.easy,
      build: _slope,
    ),
    QuestionTemplate(
      id: 'm8-triangle-medium',
      topic: _triangles,
      difficulty: Difficulty.medium,
      build: _pythagoras,
    ),
    QuestionTemplate(
      id: 'm8-triangle-hard',
      topic: _triangles,
      difficulty: Difficulty.hard,
      build: _thirdSide,
    ),
    QuestionTemplate(
      id: 'm8-chance-easy',
      topic: _chance,
      difficulty: Difficulty.easy,
      build: _savings,
    ),
    QuestionTemplate(
      id: 'm8-chance-medium',
      topic: _chance,
      difficulty: Difficulty.medium,
      build: _cards,
    ),
    QuestionTemplate(
      id: 'm8-chance-hard',
      topic: _chance,
      difficulty: Difficulty.hard,
      build: _addBalls,
    ),
  ],
  riddle: lockRiddle([
    for (var n = 11; n < 99; n += 4)
      (
        '${n % 3 + 2} katımın ${n % 5 + 3} eksiği '
            '${(n % 3 + 2) * n - n % 5 - 3} eder',
        (x) => x == n,
      ),
  ], _digitSums),
);

const _algebra = 'Cebirsel ifadeler ve eşitsizlikler';
const _triangles = 'Üçgenler ve eğim';
const _chance = 'Olasılık ve doğrusal ilişki';

/// "x² + 6x + 9" from its two lower coefficients.
String _square(int b, int c) =>
    'x²${b == 0 ? '' : ' ${b < 0 ? '−' : '+'} ${b.abs()}x'}'
    ' ${c < 0 ? '−' : '+'} ${c.abs()}';

Question _expand(Random r) {
  final a = between(r, 2, 12);
  final minus = r.nextBool();
  final b = minus ? -2 * a : 2 * a;
  return mathQuestion(
    r,
    scene:
        'Kare avlunun bir kenarı x ${minus ? '−' : '+'} $a metre. Alanı '
        '(x ${minus ? '−' : '+'} $a)² ile bulunur.',
    prompt: 'Alanın açılımı hangisidir?',
    answer: _square(b, a * a),
    traps: [
      _square(0, a * a),
      _square(b ~/ 2, a * a),
      _square(-b, a * a),
      _square(b, 2 * a),
      _square(b, -a * a),
    ],
    hint: 'Birincinin karesi, çarpımlarının iki katı, ikincinin karesi.',
    solution: '(x ${minus ? '−' : '+'} $a)² = ${_square(b, a * a)}.',
    effort: a,
  );
}

Question _factorise(Random r) {
  final a = between(r, 2, 12);
  final n = a * a;
  return mathQuestion(
    r,
    scene: 'Kapı iki çarpana ayrılınca açılacak: x² − $n',
    prompt: 'Bu ifadenin çarpanları hangisidir?',
    answer: '(x − $a)(x + $a)',
    traps: [
      '(x − $a)(x − $a)',
      '(x + $a)(x + $a)',
      '(x − $n)(x + 1)',
      '(x − ${a + 1})(x + ${a + 1})',
    ],
    hint: 'İki kare farkı, farkları ile toplamlarının çarpımıdır.',
    solution: '$n = $a². x² − $a² = (x − $a)(x + $a).',
    effort: a,
  );
}

Question _inequality(Random r) {
  final a = between(r, 2, 7);
  final most = between(r, 3, 14);
  final b = -between(r, 1, min(12, a * most - 1));
  final limit = a * most + b + between(r, 1, a);
  return signedQuestion(
    r,
    scene:
        'Asma köprü ancak ${a}x − ${-b} < $limit olunca taşıyor. x bir '
        'tam sayı.',
    prompt: 'x en çok kaç olabilir?',
    answer: most,
    traps: [most + 1, (limit + b) ~/ a, limit - b, most - 1],
    hint: 'İki yana da ${-b} ekle, sonra $a sayısına böl. x eşit olamaz.',
    solution:
        '${a}x < ${limit - b}. x = $most için ${a * most} < '
        '${limit - b}, x = ${most + 1} için sağlanmaz.',
  );
}

Question _slope(Random r) {
  final (a, b) = pick(r, [
    (1, 2), (1, 3), (2, 3), (3, 4), (1, 4), (2, 5), (3, 5), (1, 5), (4, 5), //
  ]);
  final k = between(r, 2, 8);
  return mathQuestion(
    r,
    scene:
        'Rampa yatayda ${b * k} metre ilerlerken ${a * k} metre '
        'yükseliyor.',
    prompt: 'Rampanın eğimi kaçtır?',
    answer: '$a/$b',
    traps: [
      ratio(b, a),
      '$a/${a + b}',
      ratio(b - a, b),
      '1/${b + 1}',
      '1/${b + 2}',
    ],
    hint: 'Eğim, dikey uzunluğun yatay uzunluğa oranıdır.',
    solution: '${a * k}/${b * k} = $a/$b.',
    effort: k,
  );
}

Question _pythagoras(Random r) {
  final (a, b, c) = pick(r, [(3, 4, 5), (5, 12, 13), (8, 15, 17), (7, 24, 25)]);
  final k = c < 13 ? between(r, 1, 6) : between(r, 1, 2);
  final (x, y, z) = (a * k, b * k, c * k);
  if (r.nextBool()) {
    return numberQuestion(
      r,
      scene:
          'Merdivenin ayağı surdan $x metre uzakta. Merdiven, surun $y metre '
          'yüksekliğine ulaşıyor.',
      prompt: 'Merdivenin boyu kaç metredir?',
      answer: z,
      traps: [x + y, y + 1 == z ? y + 2 : y + 1, y - x, z + 1],
      hint:
          'Dik üçgende dik kenarların kareleri toplamı, en uzun kenarın '
          'karesidir.',
      solution: '$x² + $y² = ${x * x + y * y} = $z².',
      effort: z,
    );
  }
  return numberQuestion(
    r,
    scene:
        '$z metrelik merdiven sura dayalı. Merdivenin ayağı surdan $x metre '
        'uzakta.',
    prompt: 'Merdiven kaç metre yüksekliğe ulaşır?',
    answer: y,
    traps: [z - x, z + x, y - 1, y + 2],
    hint: 'En uzun kenarın karesinden bilinen dik kenarın karesini çıkar.',
    solution: '$z² − $x² = ${z * z - x * x} = $y².',
    effort: z + 1,
  );
}

Question _thirdSide(Random r) {
  final a = between(r, 4, 12);
  final b = a + between(r, 1, 6);
  final most = r.nextBool();
  final answer = most ? a + b - 1 : b - a + 1;
  return numberQuestion(
    r,
    scene:
        'Üçgen biçimli bahçenin iki kenarı $a ve $b metre. Üçüncü kenar da '
        'tam sayı olacak.',
    prompt: 'Üçüncü kenar en ${most ? 'çok' : 'az'} kaç metre olabilir?',
    answer: answer,
    traps: most ? [a + b, a + b + 1, b] : [b - a, a, b - a + 2],
    hint: 'Üçüncü kenar, ötekilerin toplamından kısa, farkından uzundur.',
    solution: '${b - a} < x < ${a + b}. En ${most ? 'çok' : 'az'} $answer.',
    effort: most ? 0 : 1,
  );
}

Question _savings(Random r) {
  final start = between(r, 3, 20) * 5;
  final weekly = between(r, 3, 15) * 5;
  final x = between(r, 4, 12);
  final answer = start + weekly * x;
  return numberQuestion(
    r,
    scene:
        'Hazinede $start altın var. Her hafta $weekly altın ekleniyor. '
        'Altın sayısı y = ${weekly}x + $start.',
    prompt: '$x hafta sonra kaç altın olur?',
    answer: answer,
    traps: [
      weekly * x,
      (weekly + start) * x,
      start * x + weekly,
      answer + weekly,
    ],
    hint: 'x yerine hafta sayısını yaz.',
    solution: '$weekly × $x + $start = $answer.',
  );
}

Question _cards(Random r) {
  final n = pick(r, [10, 12, 15, 20]);
  final (name, test) = pick<(String, bool Function(int))>(r, [
    ('asal sayı', isPrime),
    ('3’ün katı', (k) => k % 3 == 0),
    ('tam kare', (k) => [1, 4, 9, 16].contains(k)),
    ('4’ün katı', (k) => k % 4 == 0),
  ]);
  final good = [
    for (var k = 1; k <= n; k++)
      if (test(k)) k,
  ];
  final m = good.length;
  return mathQuestion(
    r,
    scene:
        'Torbada 1’den ${switch (n) {
          10 => '10’a',
          12 => '12’ye',
          15 => '15’e',
          _ => '20’ye',
        }} '
        'kadar numaralı kartlar var. Bakmadan bir kart çekiliyor.',
    prompt: 'Karttaki sayının $name olma olasılığı kaçtır?',
    answer: ratio(m, n),
    traps: [
      ratio(m + 1, n),
      ratio(m - 1, n),
      ratio(m, n - m),
      ratio(n - m, n),
      ratio(1, n),
    ],
    hint: 'Önce uygun kartları tek tek say.',
    solution:
        'Uygun kartlar: ${good.join(', ')}. $m/$n'
        '${gcd(m, n) > 1 ? ' = ${ratio(m, n)}' : ''}.',
    effort: name == 'asal sayı' ? 1 : 0,
  );
}

Question _addBalls(Random r) {
  final red = between(r, 2, 8);
  final white = red + between(r, 2, 9);
  final answer = white - red;
  return numberQuestion(
    r,
    scene:
        'Torbada $red kırmızı, $white beyaz boncuk var. İki rengin çekilme '
        'olasılığı eşit olsun isteniyor.',
    prompt: 'Torbaya en az kaç kırmızı boncuk eklenmeli?',
    answer: answer,
    traps: [white, red + white, answer - 1, red],
    hint: 'Olasılıklar eşitse boncuk sayıları da eşittir.',
    solution: '$white − $red = $answer.',
  );
}
