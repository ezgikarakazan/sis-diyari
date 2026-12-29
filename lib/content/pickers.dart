import 'dart:math';

import '../domain/question.dart';

/// Helpers shared by the castles.

T pick<T>(Random r, List<T> items) => items[r.nextInt(items.length)];

int between(Random r, int low, int high) => low + r.nextInt(high - low + 1);

/// Three answers taken from the other entries.
List<String> others<T>(
  Random r,
  List<T> all,
  T entry,
  String Function(T) read,
) =>
    ([...all]
          ..remove(entry)
          ..shuffle(r))
        .take(3)
        .map(read)
        .toList();

/// A question answered with words. [effort] tells harder entries apart within
/// one difficulty; lists run from familiar to rare, so the index will do.
Question wordQuestion(
  Random r, {
  required String scene,
  required String prompt,
  required String answer,
  required List<String> traps,
  required String hint,
  required String solution,
  int effort = 0,
  String? word,
}) => Question(
  scene: scene,
  prompt: prompt,
  answer: answer,
  choices: [answer, ...traps]..shuffle(r),
  hint: hint,
  solution: solution,
  effort: effort,
  word: word,
);

/// A question answered with a whole number.
Question numberQuestion(
  Random r, {
  required String scene,
  required String prompt,
  required int answer,
  required List<int> traps,
  required String hint,
  required String solution,
  HintBar? hintBar,
  bool lock = false,
  int? effort,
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
    answer: grouped(answer),
    choices: [for (final v in values) grouped(v)]..shuffle(r),
    hint: hint,
    solution: solution,
    hintBar: hintBar,
    lock: lock,
    effort: effort ?? answer,
  );
}

/// Turkish groups thousands with a dot: 12500 becomes "12.500".
String grouped(int n) =>
    '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');

/// Turkish casing: i becomes İ, and İ becomes i.
String capital(String text) {
  final first = text[0] == 'i' ? 'İ' : text[0].toUpperCase();
  return first + text.substring(1);
}

String small(String text) {
  final first = switch (text[0]) {
    'İ' => 'i',
    'I' => 'ı',
    final other => other.toLowerCase(),
  };
  return first + text.substring(1);
}

/// One entry of a word list: the scene, the answer, three wrong choices split
/// by "|", and the solution. Lists run from familiar to demanding.
typedef Entry = (String scene, String answer, String traps, String why);

/// A template that asks the same thing about every entry of a list. With [note]
/// the entries also go into the word book.
QuestionTemplate wordList(
  String id,
  String topic,
  Difficulty difficulty, {
  required String prompt,
  required String hint,
  required List<Entry> entries,
  WordNote Function(Entry entry)? note,
}) => QuestionTemplate(
  id: id,
  topic: topic,
  difficulty: difficulty,
  notes: [if (note != null) ...entries.map(note)],
  build: (r) {
    final entry = pick(r, entries);
    final (scene, answer, traps, why) = entry;
    return wordQuestion(
      r,
      scene: scene,
      prompt: prompt,
      answer: answer,
      traps: traps.split('|'),
      hint: hint,
      solution: why,
      effort: entries.indexWhere((e) => e.$1 == scene),
      word: note?.call(entry).word,
    );
  },
);

/// The saying is the answer.
WordNote answerNote(Entry entry) =>
    (word: capital(entry.$2), meaning: entry.$4);

/// The saying stands in the scene, and the answer is what it advises.
WordNote adviceNote(Entry entry) => (
  word: _unquoted(entry.$1),
  meaning: '${capital(entry.$2)} öğütler. ${entry.$4}',
);

/// The saying stands in the scene, and the answer means nearly the same.
WordNote pairNote(Entry entry) => (
  word: _unquoted(entry.$1),
  meaning: 'Anlamca yakını: “${entry.$2}”. ${entry.$4}',
);

String _unquoted(String scene) => scene.replaceAll(RegExp(r'[“”]|[.]”?$'), '');

/// The word stands between quotation marks in the scene.
WordNote quotedNote(Entry entry) => (
  word: capital(RegExp('“(.+?)”').firstMatch(entry.$1)![1]!),
  meaning: '${capital(entry.$2)}. ${entry.$4}',
);

/// A gate riddle from a list of riddles and their answers.
Question Function(Random) riddles(
  List<(String riddle, String answer, String traps, String why)> all,
) => (r) {
  final (riddle, answer, traps, why) = pick(r, all);
  return wordQuestion(
    r,
    scene: 'Unutturan fısıldıyor: “$riddle”',
    prompt: 'Ben neyim?',
    answer: answer,
    traps: traps.split('|'),
    hint: 'İpuçlarını tek tek düşün. Hepsi aynı şeyi anlatıyor.',
    solution: why,
  );
};

/// Minus signs are written long, as in print.
String signed(int n) => n < 0 ? '−${grouped(-n)}' : grouped(n);

/// A question whose answer is written in symbols or may be negative. [traps]
/// run from the most to the least likely mistake; the first three that differ
/// from the answer and from each other are used.
Question mathQuestion(
  Random r, {
  required String scene,
  required String prompt,
  required String answer,
  required Iterable<String> traps,
  required String hint,
  required String solution,
  int effort = 0,
}) => wordQuestion(
  r,
  scene: scene,
  prompt: prompt,
  answer: answer,
  traps: ({...traps}..remove(answer)).take(3).toList(),
  hint: hint,
  solution: solution,
  effort: effort,
);

/// Like [mathQuestion] for whole numbers, which may be negative.
Question signedQuestion(
  Random r, {
  required String scene,
  required String prompt,
  required int answer,
  required List<int> traps,
  required String hint,
  required String solution,
}) => mathQuestion(
  r,
  scene: scene,
  prompt: prompt,
  answer: signed(answer),
  traps: [...traps, answer + 1, answer - 1, answer + 2].map(signed),
  hint: hint,
  solution: solution,
  effort: answer.abs(),
);

int gcd(int a, int b) => b == 0 ? a.abs() : gcd(b, a % b);
int lcm(int a, int b) => a ~/ gcd(a, b) * b;

/// A fraction in lowest terms, such as "−3/4" or "2".
String ratio(int top, int bottom) {
  final g = gcd(top, bottom) * (bottom < 0 ? -1 : 1);
  final (t, b) = (top ~/ g, bottom ~/ g);
  return b == 1 ? signed(t) : '${signed(t)}/$b';
}

/// Raised digits, for powers.
String power(int n) => '$n'
    .replaceAll('-', '⁻')
    .replaceAllMapped(RegExp(r'\d'), (m) => '⁰¹²³⁴⁵⁶⁷⁸⁹'[int.parse(m[0]!)]);

typedef Clue = (String text, bool Function(int) fits);

/// A lock riddle: one clue from each list, with exactly one two-digit answer.
Question Function(Random) lockRiddle(List<Clue> first, List<Clue> second) {
  late final riddles = [
    for (final a in first)
      for (final b in second)
        if ([
              for (var n = 10; n < 100; n++)
                if (a.$2(n) && b.$2(n)) n,
            ]
            case [final only])
          (a.$1, b.$1, only),
  ];
  return (r) {
    final (a, b, answer) = pick(r, riddles);
    return numberQuestion(
      r,
      scene:
          'Unutturan fısıldıyor: “İki basamaklı bir sayıyım. ${capital(a)}. '
          '${capital(b)}.”',
      prompt: 'Ben kimim?',
      answer: answer,
      traps: [answer + 1, answer - 1, answer + 9],
      lock: true,
      hint: 'Önce birinci ipucuna uyan sayıları yaz, sonra ikinciye bak.',
      solution: '$answer iki ipucuna da uyan tek sayıdır.',
    );
  };
}

int digitSum(int n) => n ~/ 10 + n % 10;

bool isPrime(int n) =>
    n > 1 && ![for (var d = 2; d * d <= n; d++) n % d].contains(0);
