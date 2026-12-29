import '../domain/progress.dart';
import '../domain/question.dart';
import 'castles.dart';

/// The word book of a school year: its topics, and every word they can teach.
Map<String, List<WordNote>> wordBook(int grade) {
  final pages = <String, List<WordNote>>{};
  final seen = <String>{};
  for (final castle in castlesOf(grade)) {
    for (final template in castle.templates) {
      for (final note in template.notes) {
        // Two kinds of question can teach the same word.
        if (seen.add(note.word)) {
          pages.putIfAbsent(template.topic, () => []).add(note);
        }
      }
    }
  }
  return pages;
}

/// How many words of a school year the player knows, out of how many.
(int, int) wordCount(Progress progress, int grade) {
  final all = wordBook(grade).values.expand((notes) => notes);
  return (
    all.where((note) => progress.words.contains(note.word)).length,
    all.length,
  );
}
