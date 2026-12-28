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
}) => Question(
  scene: scene,
  prompt: prompt,
  answer: answer,
  choices: [answer, ...traps]..shuffle(r),
  hint: hint,
  solution: solution,
  effort: effort,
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
