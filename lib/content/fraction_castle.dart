import 'dart:math';

import '../domain/question.dart';

/// The first castle of Sayıtaş Dağları. Every question is a draft waiting for
/// teacher approval.
final fractionCastle = Castle(
  id: 'math5-fraction-bridge',
  name: 'Kesir Köprüsü',
  region: 'Sayıtaş Dağları',
  unit: 'Sayılar ve Nicelikler 2',
  before: 'Köprüde nöbetçiler var Komutanım. Sayacaktım da… sayıları unuttum.',
  after: 'Köprü kurtuldu Komutanım! Köylüler sizi hatırlıyor. Ben de… sanırım.',
  templates: const [
    QuestionTemplate(
      id: 'amount-easy',
      topic: 'Bir çokluğun kesri',
      difficulty: Difficulty.easy,
      build: _unitFractionOfAmount,
    ),
    QuestionTemplate(
      id: 'amount-medium',
      topic: 'Bir çokluğun kesri',
      difficulty: Difficulty.medium,
      build: _awakeGuards,
    ),
    QuestionTemplate(
      id: 'amount-hard',
      topic: 'Bir çokluğun kesri',
      difficulty: Difficulty.hard,
      build: _breadLeft,
    ),
    QuestionTemplate(
      id: 'equivalent-easy',
      topic: 'Kesri tanıma ve denk kesirler',
      difficulty: Difficulty.easy,
      build: _denominator,
    ),
    QuestionTemplate(
      id: 'equivalent-medium',
      topic: 'Kesri tanıma ve denk kesirler',
      difficulty: Difficulty.medium,
      build: _equivalent,
    ),
    QuestionTemplate(
      id: 'equivalent-hard',
      topic: 'Kesri tanıma ve denk kesirler',
      difficulty: Difficulty.hard,
      build: _banner,
    ),
    QuestionTemplate(
      id: 'sum-easy',
      topic: 'Kesirlerle toplama ve çıkarma',
      difficulty: Difficulty.easy,
      build: _sameDenominatorSum,
    ),
    QuestionTemplate(
      id: 'sum-medium',
      topic: 'Kesirlerle toplama ve çıkarma',
      difficulty: Difficulty.medium,
      build: _relatedDenominatorSum,
    ),
    QuestionTemplate(
      id: 'sum-hard',
      topic: 'Kesirlerle toplama ve çıkarma',
      difficulty: Difficulty.hard,
      build: _roadLeft,
    ),
  ],
  riddle: _digitRiddle,
);

// ---- Fraction of an amount ----

Question _unitFractionOfAmount(Random r) {
  final b = _pick(r, [2, 3, 4, 5, 6]);
  final part = _between(r, 3, 9);
  final total = b * part;
  return _numeric(
    r,
    scene:
        'Okçuların $total oku var. Okların ${_frac(1, b)} kadarı yağmurda '
        'ıslanmış.',
    prompt: 'Kaç ok ıslanmış?',
    answer: part,
    traps: [total - part, total - b, part + 1, part - 1],
    hintBar: HintBar(b, 1),
    hint: '$total oku $b eşit gruba ayır. Bir grupta kaç ok olur?',
    solution: '$total ÷ $b = $part. Islanan ok sayısı $part.',
  );
}

Question _awakeGuards(Random r) {
  final (a, b) = _pick(r, [(3, 8), (5, 8), (2, 5), (3, 5), (3, 4), (2, 3)]);
  final part = _between(r, 3, 6);
  final total = b * part;
  final asleep = a * part;
  return _numeric(
    r,
    scene: 'Köprüde $total nöbetçi var. ${_fracOf(a, b)} uyuyor.',
    prompt: 'Kaç nöbetçi uyanık?',
    answer: total - asleep,
    traps: [asleep, part, total - part, total - a, total - asleep + 1],
    hintBar: HintBar(b, a),
    hint: 'Önce uyuyanları bulalım mı? $total nöbetçiyi $b eşit gruba ayır.',
    solution:
        '$total ÷ $b = $part ve $part × $a = $asleep nöbetçi uyuyor. '
        '$total − $asleep = ${total - asleep} nöbetçi uyanık.',
  );
}

Question _breadLeft(Random r) {
  final b = _pick(r, [3, 4, 5]);
  final c = _pick(r, [2, 3, 4]);
  // Both the first share and the share of the rest must be whole numbers.
  final options = [
    for (var n = 20; n <= 60; n++)
      if (n % b == 0 && (n - n ~/ b) % c == 0) n,
  ];
  final total = _pick(r, options);
  final morning = total ~/ b;
  final rest = total - morning;
  final noon = rest ~/ c;
  final left = rest - noon;
  return _numeric(
    r,
    scene:
        'Kampta $total ekmek var. ${_fracOf(1, b)} sabah, kalanın '
        '${_fracOf(1, c)} öğlen yendi.',
    prompt: 'Kaç ekmek kaldı?',
    answer: left,
    traps: [rest, noon, morning + noon, morning, left + 2],
    hintBar: HintBar(b, 1),
    hint: 'Önce sabah yenenleri çıkar. Öğlen için kalan ekmeklere bak.',
    solution:
        'Sabah $morning ekmek yendi, $rest kaldı. Öğlen $noon ekmek '
        'yendi. $rest − $noon = $left.',
  );
}

// ---- Reading fractions and equivalent fractions ----

Question _denominator(Random r) {
  final (a, b) = _pick(r, [(3, 4), (2, 5), (5, 6), (3, 8), (4, 7), (5, 9)]);
  return _numeric(
    r,
    scene: 'Kapının üstüne ${_frac(a, b)} kazınmış.',
    prompt: 'Bu kesrin paydası kaçtır?',
    answer: b,
    traps: [a, a + b, b - a, b + 1],
    hintBar: HintBar(b, a),
    hint: 'Payda, bütünün kaç eşit parçaya bölündüğünü söyler.',
    solution: '${_frac(a, b)} kesrinde çizginin altındaki sayı paydadır: $b.',
  );
}

Question _equivalent(Random r) {
  final (a, b) = _pick(r, [(1, 2), (2, 3), (3, 4), (2, 5), (3, 5), (5, 6)]);
  final k = _between(r, 2, 5);
  return _numeric(
    r,
    scene:
        'Köprünün iki kilidi aynı kesri bekliyor. Birinde ${_frac(a, b)}, '
        'ötekinde ?/${b * k} yazıyor.',
    prompt: 'Soru işaretinin yerine hangi sayı gelmeli?',
    answer: a * k,
    traps: [a, a + k, b * k - b + a, a * k + 1, a * k - 1],
    hintBar: HintBar(b, a),
    hint: '$b sayısını kaçla çarparsan ${b * k} olur? Payı da onunla çarp.',
    solution:
        '$b × $k = ${b * k} olduğu için payı da $k ile çarparız: '
        '$a × $k = ${a * k}.',
  );
}

Question _banner(Random r) {
  final (a, b) = _pick(r, [(1, 2), (2, 3), (3, 4), (2, 5), (3, 5)]);
  final k = _between(r, 4, 6);
  final total = b * k;
  final painted = a * k;
  final extra = _between(r, 2, 3);
  final left = total - painted - extra;
  return _numeric(
    r,
    scene:
        'Sancak $total eş kareden oluşuyor. ${_fracOf(a, b)} boyandı, '
        'sonra $extra kare daha boyandı.',
    prompt: 'Boyanmamış kaç kare kaldı?',
    answer: left,
    traps: [total - painted, painted + extra, painted, left + extra * 2],
    hintBar: HintBar(b, a),
    hint: '${_frac(a, b)} kesrini paydası $total olacak biçimde genişlet.',
    solution:
        '${_frac(a, b)} = ${_frac(painted, total)}. '
        '$painted + $extra = ${painted + extra} kare boyalı. '
        '$total − ${painted + extra} = $left.',
  );
}

// ---- Adding and subtracting fractions ----

Question _sameDenominatorSum(Random r) {
  final n = _pick(r, [5, 7, 8, 9]);
  final a = _between(r, 1, n - 3);
  final b = _between(r, 1, n - 1 - a);
  return _fractional(
    r,
    scene:
        'Kandilin yağının ${_fracOf(a, n)} dün, ${_fracOf(b, n)} bugün '
        'yandı.',
    prompt: 'Toplam yağın kaçta kaçı yandı?',
    answer: (a + b, n),
    traps: [(a + b, 2 * n), (a + b + 1, n), (a + b - 1, n), (n, a + b)],
    hintBar: HintBar(n, a, b),
    hint: 'Parçalar aynı büyüklükte. Yalnızca payları topla.',
    solution: '$a + $b = ${a + b}, payda aynı kalır: ${_frac(a + b, n)}.',
  );
}

Question _relatedDenominatorSum(Random r) {
  final (a, b, c, k) = _pick(r, [
    (1, 4, 3, 2),
    (1, 2, 1, 3),
    (1, 3, 1, 3),
    (2, 5, 3, 2),
    (1, 2, 3, 4),
    (2, 3, 1, 3),
  ]);
  final n = b * k;
  final sum = a * k + c;
  return _fractional(
    r,
    scene:
        'Haberci yolun ${_fracOf(a, b)} yürüdü, ${_fracOf(c, n)} at '
        'sırtında geçti.',
    prompt: 'Yolun kaçta kaçını tamamladı?',
    answer: (sum, n),
    traps: [(a + c, b + n), (a + c, n), (sum + 1, n), (sum - 1, n)],
    hintBar: HintBar(n, a * k, c),
    hint: 'Önce ${_frac(a, b)} kesrini paydası $n olacak biçimde yaz.',
    solution:
        '${_frac(a, b)} = ${_frac(a * k, n)}. '
        '${_frac(a * k, n)} + ${_frac(c, n)} = ${_frac(sum, n)}.',
  );
}

Question _roadLeft(Random r) {
  final (a, b, c, k) = _pick(r, [
    (1, 4, 3, 2),
    (1, 2, 1, 3),
    (1, 3, 2, 3),
    (2, 5, 3, 2),
    (1, 2, 3, 4),
    (1, 3, 1, 4),
  ]);
  final n = b * k;
  final done = a * k + c;
  return _fractional(
    r,
    scene:
        'Ordu sisli yolun ${_fracOf(a, b)} sabah, ${_fracOf(c, n)} öğlen '
        'geçti.',
    prompt: 'Yolun kaçta kaçı kaldı?',
    answer: (n - done, n),
    traps: [(done, n), (n - a - c, n), (n - done + 1, n), (n - c, n), (1, n)],
    hintBar: HintBar(n, a * k, c),
    hint: 'Önce geçilen yolu bul. Yolun tamamı ${_frac(n, n)} eder.',
    solution:
        '${_frac(a, b)} = ${_frac(a * k, n)}. Geçilen yol '
        '${_frac(done, n)}. ${_frac(n, n)} − ${_frac(done, n)} = '
        '${_frac(n - done, n)}.',
  );
}

// ---- Gate riddle ----

Question _digitRiddle(Random r) {
  final ones = _between(r, 1, 4);
  final gap = _between(r, 2, 4);
  final tens = ones + gap;
  final sum = tens + ones;
  final answer = tens * 10 + ones;
  final sameSum = [
    for (var t = 1; t <= 9; t++)
      if (sum - t >= 0 && sum - t <= 9 && t != tens && t != ones)
        t * 10 + sum - t,
  ]..shuffle(r);
  return _numeric(
    r,
    scene:
        'Unutturan fısıldıyor: “İki basamaklı bir sayıyım. '
        'Rakamlarımın toplamı $sum. Rakamlarımın yerini değiştirirsen '
        '${gap * 9} azalırım.”',
    prompt: 'Ben kimim?',
    answer: answer,
    traps: [ones * 10 + tens, ...sameSum],
    lock: true,
    hint:
        'Rakamları toplamı $sum olan sayıları dene. Onlar basamağı daha '
        'büyük olmalı.',
    solution:
        '$tens + $ones = $sum ve $answer − ${ones * 10 + tens} = '
        '${gap * 9}. Sayı $answer.',
  );
}

// ---- Helpers ----

T _pick<T>(Random r, List<T> items) => items[r.nextInt(items.length)];

int _between(Random r, int low, int high) => low + r.nextInt(high - low + 1);

String _frac(int a, int b) => '$a/$b';

/// Such as "3/8’i" or "1/3’ü". The suffix follows how the denominator is read.
String _fracOf(int a, int b) {
  const units = {
    1: 'i', 2: 'si', 3: 'ü', 4: 'ü', 5: 'i', //
    6: 'sı', 7: 'si', 8: 'i', 9: 'u',
  };
  const tens = {1: 'u', 2: 'si', 3: 'u', 4: 'ı', 5: 'si'};
  return '$a/$b’${b % 10 == 0 ? tens[b ~/ 10] : units[b % 10]}';
}

Question _numeric(
  Random r, {
  required String scene,
  required String prompt,
  required int answer,
  required List<int> traps,
  required String hint,
  required String solution,
  HintBar? hintBar,
  bool lock = false,
}) {
  final values = <int>{answer};
  // Traps are common mistakes; nearby numbers fill in when there are too few.
  for (final v in [...traps, for (var d = 1; d < 9; d++) answer + d]) {
    if (values.length == 4) break;
    if (v > 0) values.add(v);
  }
  return Question(
    scene: scene,
    prompt: prompt,
    answer: '$answer',
    choices: [for (final v in values) '$v']..shuffle(r),
    hint: hint,
    solution: solution,
    hintBar: hintBar,
    lock: lock,
  );
}

Question _fractional(
  Random r, {
  required String scene,
  required String prompt,
  required (int, int) answer,
  required List<(int, int)> traps,
  required String hint,
  required String solution,
  HintBar? hintBar,
}) {
  final values = <(int, int)>[answer];
  final n = answer.$2;
  for (final v in [...traps, for (var i = 1; i < n; i++) (i, n)]) {
    if (values.length == 4) break;
    // An equivalent fraction would also be correct, so it cannot be a choice.
    final duplicate = values.any((o) => o.$1 * v.$2 == v.$1 * o.$2);
    if (v.$1 > 0 && !duplicate) values.add(v);
  }
  return Question(
    scene: scene,
    prompt: prompt,
    answer: _frac(answer.$1, answer.$2),
    choices: [for (final v in values) _frac(v.$1, v.$2)]..shuffle(r),
    hint: hint,
    solution: solution,
    hintBar: hintBar,
  );
}
