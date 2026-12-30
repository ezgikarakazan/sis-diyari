import 'dart:math';

import '../domain/progress.dart';
import '../domain/question.dart';
import 'castles.dart';

/// A question a village child has tried to solve. The player checks the answer,
/// puts it right and picks the tip that explains it.
class Lesson {
  const Lesson({
    required this.question,
    required this.claim,
    required this.tips,
  });

  final Question question;

  /// What the child thinks the answer is.
  final String claim;

  /// Three explanations. Only the question's own hint fits.
  final List<String> tips;

  bool get claimRight => claim == question.answer;

  /// What is left to choose from when the child was wrong.
  List<String> get others => [
    for (final choice in question.choices)
      if (choice != claim) choice,
  ];
}

/// A topic of a school year, and where it belongs.
typedef Topic = ({Castle castle, String name});

/// The topics of the first chapter.
List<Topic> topicsOf(int grade) => _topics(castlesOf(grade));

/// Every topic of a school year, science and social studies included.
List<Topic> allTopicsOf(int grade) => _topics(subjectCastlesOf(grade));

/// The topics the player has reached.
List<Topic> openTopics(Progress progress) => _topics(openSubjects(progress));

List<Topic> _topics(List<Castle> castles) => [
  for (final castle in castles)
    for (final name in {for (final t in castle.templates) t.topic})
      (castle: castle, name: name),
];

/// Three topics children need help with. Those the player knows least come
/// first, because explaining is a good way to learn.
List<Topic> topicsToTeach(Progress progress, Random random) {
  double share(Topic topic) {
    final record = progress.topic(topic.castle.id, topic.name);
    return record.asked == 0 ? .75 : record.share;
  }

  final all = openTopics(progress)..shuffle(random);
  final order = [for (final topic in all) (topic, share(topic))]
    ..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (topic, _) in order.take(3)) topic];
}

/// A lesson on [topic], or on another level when there is none of [level].
Lesson lessonOn(Topic topic, Difficulty level, Random random) {
  final own = topic.castle.templates.where((t) => t.topic == topic.name);
  final fitting = own.where((t) => t.difficulty == level).toList();
  final pool = fitting.isEmpty ? own.toList() : fitting;
  Question? question;
  for (var i = 0; i < 80 && question == null; i++) {
    // After a while any level will do, as long as it has choices.
    final from = i < 40 ? pool : own.toList();
    final next = from[random.nextInt(from.length)].build(random);
    if (next.chosen && next.choices.length > 2) question = next;
  }
  final asked = question!;
  final wrong = [
    for (final choice in asked.choices)
      if (choice != asked.answer) choice,
  ];
  final strange = <String>{};
  final foreign = [
    for (final template in topic.castle.templates)
      if (template.topic != topic.name) template,
  ]..shuffle(random);
  for (final template in foreign) {
    final hint = template.build(random).hint;
    if (hint != asked.hint) strange.add(hint);
    if (strange.length == 2) break;
  }
  return Lesson(
    question: asked,
    claim: random.nextInt(3) == 0
        ? asked.answer
        : wrong[random.nextInt(wrong.length)],
    tips: [asked.hint, ...strange]..shuffle(random),
  );
}
