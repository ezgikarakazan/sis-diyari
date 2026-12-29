import 'dart:math';

import '../domain/question.dart';
import 'pickers.dart';

/// The second castle of Sayıtaş Dağları. Every question is a draft waiting for
/// teacher approval.
final numberCastle = Castle(
  id: 'math5-number-pass',
  grade: 5,
  map: 'numbers',
  name: 'Sayı Geçidi',
  region: 'Sayıtaş Dağları',
  unit: 'Sayılar ve Nicelikler 1',
  before:
      'Geçidin bekçisi büyük sayıları unutmuş Komutanım. Kervanlar yolda '
      'kaldı!',
  after: 'Geçit açıldı Komutanım! Bekçi artık milyonları bile sayıyor.',
  templates: const [
    QuestionTemplate(
      id: 'large-easy',
      topic: 'Büyük sayılar ve basamaklar',
      difficulty: Difficulty.easy,
      build: _digitValue,
    ),
    QuestionTemplate(
      id: 'large-medium',
      topic: 'Büyük sayılar ve basamaklar',
      difficulty: Difficulty.medium,
      build: _rounding,
    ),
    QuestionTemplate(
      id: 'large-hard',
      topic: 'Büyük sayılar ve basamaklar',
      difficulty: Difficulty.hard,
      build: _digitCards,
    ),
    QuestionTemplate(
      id: 'large-order',
      topic: 'Büyük sayılar ve basamaklar',
      difficulty: Difficulty.easy,
      build: _orderNumbers,
    ),
    QuestionTemplate(
      id: 'operation-easy',
      topic: 'Dört işlem problemleri',
      difficulty: Difficulty.easy,
      build: _grainLeft,
    ),
    QuestionTemplate(
      id: 'operation-medium',
      topic: 'Dört işlem problemleri',
      difficulty: Difficulty.medium,
      build: _caravan,
    ),
    QuestionTemplate(
      id: 'operation-hard',
      topic: 'Dört işlem problemleri',
      difficulty: Difficulty.hard,
      build: _tents,
    ),
    QuestionTemplate(
      id: 'operation-match',
      topic: 'Dört işlem problemleri',
      difficulty: Difficulty.medium,
      build: _matchResults,
    ),
    QuestionTemplate(
      id: 'pattern-easy',
      topic: 'Örüntüler ve işlem sırası',
      difficulty: Difficulty.easy,
      build: _pattern,
    ),
    QuestionTemplate(
      id: 'pattern-medium',
      topic: 'Örüntüler ve işlem sırası',
      difficulty: Difficulty.medium,
      build: _operationOrder,
    ),
    QuestionTemplate(
      id: 'pattern-hard',
      topic: 'Örüntüler ve işlem sırası',
      difficulty: Difficulty.hard,
      build: _brackets,
    ),
  ],
  riddle: _multipleRiddle,
);

// ---- Large numbers ----

const _places = ['birler', 'onlar', 'yüzler', 'binler', 'on binler'];

Question _digitValue(Random r) {
  // Five different digits without a zero, so every digit has one place.
  final digits = (List.generate(9, (i) => i + 1)..shuffle(r)).take(5).toList();
  final number = digits.fold(0, (n, d) => n * 10 + d);
  final place = between(r, 1, 4);
  final digit = digits[4 - place];
  final value = digit * pow(10, place).toInt();
  return numberQuestion(
    r,
    scene: 'Geçidin kapısına ${grouped(number)} sayısı kazınmış.',
    prompt: 'Bu sayıda $digit rakamının basamak değeri kaçtır?',
    answer: value,
    traps: [digit, value * 10, value ~/ 10, digit * 1000],
    hint: '$digit rakamı hangi basamakta? Rakamı o basamakla çarp.',
    solution:
        '$digit, ${_places[place]} basamağında. Basamak değeri '
        '${grouped(value)}.',
    effort: place,
  );
}

Question _rounding(Random r) {
  final unit = pick(r, [100, 1000]);
  var number = between(r, 12000, 89000);
  // Halfway numbers are left out, so rounding is never a matter of taste.
  while (number % unit == 0 || number % unit == unit ~/ 2) {
    number++;
  }
  final down = number ~/ unit * unit;
  final up = down + unit;
  final answer = number % unit > unit ~/ 2 ? up : down;
  final name = unit == 100 ? 'yüzlüğe' : 'binliğe';
  return numberQuestion(
    r,
    scene:
        'Kervanda ${grouped(number)} altın var. Bekçi sayıyı en yakın $name '
        'yuvarlayıp deftere yazacak.',
    prompt: 'Deftere hangi sayıyı yazar?',
    answer: answer,
    traps: [answer == up ? down : up, up + unit, down - unit],
    hint:
        'Sayı ${grouped(down)} ile ${grouped(up)} arasında. Hangisine daha '
        'yakın?',
    solution: '${grouped(number)}, ${grouped(answer)} sayısına daha yakındır.',
    effort: unit == 100 ? 1 : 0,
  );
}

Question _digitCards(Random r) {
  final digits = (List.generate(10, (i) => i)..shuffle(r)).take(4).toList()
    ..sort();
  final largest = r.nextBool();
  final numbers = _arrangements(digits);
  final answer = largest ? numbers.last : numbers.first;
  return numberQuestion(
    r,
    scene:
        'Kapının önünde dört taş var: ${digits.join(', ')}. Her taş bir kez '
        'kullanılacak. Sayı sıfırla başlayamaz.',
    prompt:
        'Yazılabilecek en ${largest ? 'büyük' : 'küçük'} dört basamaklı sayı '
        'kaçtır?',
    answer: answer,
    traps: largest
        ? [
            numbers[numbers.length - 2],
            numbers.first,
            numbers[numbers.length - 3],
          ]
        : [numbers[1], numbers.last, numbers[2]],
    hint: largest
        ? 'En büyük rakamı en soldaki basamağa koy.'
        : digits.contains(0)
        ? 'Sıfırdan farklı en küçük rakamla başla.'
        : 'En küçük rakamı en soldaki basamağa koy.',
    solution: largest
        ? 'Rakamları büyükten küçüğe dizeriz: ${grouped(answer)}.'
        : digits.contains(0)
        ? 'Sıfır başa gelemez. En küçük sayı ${grouped(answer)}.'
        : 'Rakamları küçükten büyüğe dizeriz: ${grouped(answer)}.',
    effort: digits.contains(0) && !largest ? 1 : 0,
  );
}

/// Every four-digit number the digits can make, in order.
List<int> _arrangements(List<int> digits) {
  final result = <int>[];
  void extend(int number, List<int> left) {
    if (left.isEmpty) {
      if (number >= 1000) result.add(number);
      return;
    }
    for (final d in left) {
      extend(number * 10 + d, [...left]..remove(d));
    }
  }

  extend(0, digits);
  return result..sort();
}

// ---- Word problems ----

Question _grainLeft(Random r) {
  final total = between(r, 24, 78) * 50;
  final used = between(r, 6, 20) * 50;
  return numberQuestion(
    r,
    scene:
        'Ambarda ${grouped(total)} kilo buğday vardı. Köylülere '
        '${grouped(used)} kilosu dağıtıldı.',
    prompt: 'Ambarda kaç kilo buğday kaldı?',
    answer: total - used,
    traps: [total + used, total - used + 100, total - used - 100],
    hint: 'Dağıtılınca buğday azalır. Hangi işlemi yapmalısın?',
    solution:
        '${grouped(total)} − ${grouped(used)} = ${grouped(total - used)}.',
  );
}

Question _caravan(Random r) {
  final carts = between(r, 12, 28);
  final sacks = between(r, 11, 24);
  final answer = carts * sacks;
  return numberQuestion(
    r,
    scene: 'Geçitten $carts araba geçecek. Her arabada $sacks çuval un var.',
    prompt: 'Arabalarda toplam kaç çuval un var?',
    answer: answer,
    traps: [carts + sacks, answer + carts, answer - sacks, answer + 10],
    hint:
        'Aynı sayıda çuval taşıyan $carts araba var. Tek tek toplamak yerine '
        'ne yapabilirsin?',
    solution: '$carts × $sacks = $answer.',
  );
}

Question _tents(Random r) {
  final size = pick(r, [6, 8, 9, 12]);
  final full = between(r, 7, 15);
  final rest = between(r, 1, size - 1);
  final people = size * full + rest;
  return numberQuestion(
    r,
    scene:
        'Bu gece $people asker çadırlarda uyuyacak. Bir çadıra en çok $size '
        'asker sığıyor.',
    prompt: 'En az kaç çadır kurulmalı?',
    answer: full + 1,
    traps: [full, full + 2, rest, full - 1],
    hint: 'Bölme yap. Kalan askerler dışarıda mı uyuyacak?',
    solution:
        '$people ÷ $size işleminde bölüm $full, kalan $rest. Kalanlar için '
        'bir çadır daha gerekir: ${full + 1}.',
    effort: size,
  );
}

// ---- Patterns and order of operations ----

Question _pattern(Random r) {
  final start = between(r, 3, 20);
  final step = between(r, 4, 12);
  final terms = [for (var i = 0; i < 4; i++) start + i * step];
  return numberQuestion(
    r,
    scene: 'Köprünün taşlarına sayılar yazılmış: ${terms.join(', ')}, …',
    prompt: 'Sıradaki taşta hangi sayı var?',
    answer: start + 4 * step,
    traps: [terms.last + step + 1, terms.last + 1, start + 5 * step],
    hint: 'Yan yana iki taş arasındaki fark kaç? Her seferinde aynı mı?',
    solution:
        'Sayılar $step artıyor: ${terms.last} + $step = '
        '${start + 4 * step}.',
    effort: step,
  );
}

Question _operationOrder(Random r) {
  final a = between(r, 5, 20);
  final b = between(r, 3, 9);
  final c = between(r, 3, 9);
  final minus = r.nextBool() && a * 3 > b * c;
  final first = minus ? a * 3 : a;
  final answer = minus ? first - b * c : first + b * c;
  final sign = minus ? '−' : '+';
  return numberQuestion(
    r,
    scene: 'Kilitte bir işlem yazıyor: $first $sign $b × $c',
    prompt: 'İşlemin sonucu kaçtır?',
    answer: answer,
    traps: [
      minus ? (first - b).abs() * c : (first + b) * c,
      minus ? first + b * c : first + b + c,
      answer + b,
    ],
    hint: 'Toplama, çıkarma ve çarpma bir aradaysa önce çarpma yapılır.',
    solution: '$b × $c = ${b * c}. $first $sign ${b * c} = $answer.',
  );
}

Question _brackets(Random r) {
  final guards = between(r, 4, 9);
  final archers = between(r, 3, 8);
  final groups = between(r, 3, 7);
  final away = between(r, 2, 9);
  final answer = groups * (guards + archers) - away;
  return numberQuestion(
    r,
    scene:
        '$groups kulenin her birinde $guards nöbetçi ve $archers okçu vardı. '
        'Sonra $away asker haber getirmeye gitti.',
    prompt: 'Kulelerde toplam kaç asker kaldı?',
    answer: answer,
    traps: [
      groups * (guards + archers),
      groups * guards + archers - away,
      answer + 2 * away,
    ],
    hint: 'Önce bir kulede kaç asker olduğunu bul.',
    solution:
        '$groups × ($guards + $archers) = ${groups * (guards + archers)}. '
        '${groups * (guards + archers)} − $away = $answer.',
  );
}

// ---- Arranging numbers ----

Question _orderNumbers(Random r) {
  // Close together, so the leading digit alone does not settle it.
  final start = between(r, 21, 89) * 1000;
  final numbers = <int>{};
  while (numbers.length < 4) {
    numbers.add(start + between(r, 1, 99) * 10);
  }
  final sorted = numbers.toList()..sort();
  return Question.arrange(
    scene: 'Dört kervan geldi. Altını en az olan önce geçecek.',
    prompt: 'Sayıları küçükten büyüğe sırala.',
    pairs: {for (final (i, n) in sorted.indexed) '${i + 1}': grouped(n)},
    shuffled: ([...sorted]..shuffle(r)).map(grouped).toList(),
    hint: 'Binler basamağı aynı. Yüzler basamağını karşılaştır.',
    solution: 'Soldan başlayıp ilk farklı basamağı karşılaştırırız.',
  );
}

Question _matchResults(Random r) {
  final pairs = <String, String>{};
  while (pairs.length < 3) {
    final a = between(r, 6, 15);
    final b = between(r, 4, 9);
    final result = '${a * b}';
    if (!pairs.containsValue(result)) pairs['$a × $b'] = result;
  }
  return Question.arrange(
    scene: 'Bekçi üç sandığın üstüne işlemi yazmış ama sonuçları karıştırmış.',
    prompt: 'İşlemleri sonuçlarıyla eşleştir.',
    pairs: pairs,
    shuffled: pairs.values.toList()..shuffle(r),
    hint: 'En kolay bildiğin çarpmadan başla.',
    solution: 'Her sandığın üstündeki çarpmayı yaparak sonucu buluruz.',
  );
}

// ---- Gate riddle ----

Question _multipleRiddle(Random r) {
  // Only clues that leave exactly one two-digit number.
  final clues = <(int, int, int)>[
    for (var k = 6; k <= 9; k++)
      for (var sum = 2; sum <= 18; sum++)
        if ([
              for (var n = 10; n < 100; n++)
                if (n % k == 0 && n ~/ 10 + n % 10 == sum) n,
            ]
            case [final only])
          (k, sum, only),
  ];
  final (k, sum, answer) = pick(r, clues);
  return numberQuestion(
    r,
    scene:
        'Unutturan fısıldıyor: “İki basamaklı bir sayıyım. $k ile kalansız '
        'bölünürüm. Rakamlarımın toplamı $sum.”',
    prompt: 'Ben kimim?',
    answer: answer,
    traps: [answer + k, answer - k, answer + 1, answer + 9],
    lock: true,
    hint: '$k ile çarpım tablosunu say ve rakamları topla.',
    solution: '$answer, $k ile kalansız bölünür ve rakamlarının toplamı $sum.',
  );
}
