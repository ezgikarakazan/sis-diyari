import 'dart:math';

import '../domain/progress.dart';
import '../domain/question.dart';
import 'lessons.dart';

/// What will be asked: a topic and how hard the question is.
typedef Task = (Topic, Difficulty);

/// Questions of a Büyük Kuşatma, as many as in a mock exam.
const examLength = 20;

/// Questions of one round of training.
const trainingLength = 10;

/// All subjects the player has reached, mixed as in a mock exam. Every topic
/// comes up once at a medium level before any comes up again.
List<Task> examTasks(Progress progress, Random random) {
  final topics = openTopics(progress)..shuffle(random);
  return [
    for (var i = 0; i < examLength; i++)
      (
        topics[i % topics.length],
        i < topics.length
            ? Difficulty.medium
            : i.isEven
            ? Difficulty.easy
            : Difficulty.hard,
      ),
  ]..shuffle(random);
}

/// A round of training. Topics the player knows least come up most, and the
/// level follows how well a topic goes.
List<Task> trainingTasks(Progress progress, Random random) {
  final topics = openTopics(progress);
  double weight(Topic topic) {
    final record = progress.topic(topic.castle.id, topic.name);
    return record.asked == 0 ? 1 : 1.3 - record.share;
  }

  Difficulty level(Topic topic) {
    final record = progress.topic(topic.castle.id, topic.name);
    return record.asked < 3
        ? Difficulty.easy
        : record.share > .8
        ? Difficulty.hard
        : Difficulty.medium;
  }

  final tasks = <Task>[];
  while (tasks.length < trainingLength) {
    // The last few topics rest for a moment.
    final rested = [
      for (final topic in topics)
        if (!tasks.reversed.take(4).any((task) => task.$1 == topic)) topic,
    ];
    var at =
        random.nextDouble() *
        rested.fold(0.0, (sum, topic) => sum + weight(topic));
    final topic = rested.firstWhere(
      (topic) => (at -= weight(topic)) < 0,
      orElse: () => rested.last,
    );
    tasks.add((topic, level(topic)));
  }
  return tasks;
}
