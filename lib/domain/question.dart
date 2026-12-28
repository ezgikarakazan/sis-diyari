import 'dart:math';

/// The difficulty the child picks every turn.
enum Difficulty {
  easy('Kolay', steps: 1, gold: 10),
  medium('Orta', steps: 2, gold: 20),
  hard('Zor', steps: 3, gold: 30);

  const Difficulty(this.label, {required this.steps, required this.gold});

  final String label;

  /// Steps earned by a correct first try.
  final int steps;

  /// Gold earned by a correct answer.
  final int gold;
}

/// The fraction bar drawn with a hint: of [parts] equal parts, [first] get one
/// colour and [second] get another.
class HintBar {
  const HintBar(this.parts, this.first, [this.second = 0]);

  final int parts;
  final int first;
  final int second;
}

/// A single question on screen, with its numbers settled.
class Question {
  Question({
    required this.scene,
    required this.prompt,
    required this.answer,
    required List<String> choices,
    required this.hint,
    required this.solution,
    this.hintBar,
    this.lock = false,
  }) : choices = List.unmodifiable(choices) {
    if (choices.toSet().length != choices.length) {
      throw ArgumentError('Choices must all differ: $choices');
    }
    if (!choices.contains(answer)) {
      throw ArgumentError('The answer is missing from the choices: $answer');
    }
  }

  /// The story sentence. A question should be part of the scene.
  final String scene;
  final String prompt;
  final String answer;
  final List<String> choices;

  /// The hint Mürekkep gives after the first mistake.
  final String hint;

  /// The short solution shown after the second mistake.
  final String solution;

  /// The drawing shown with the hint.
  final HintBar? hintBar;

  /// When true, a two-digit lock is turned instead of picking a choice.
  final bool lock;
}

/// A question pattern whose numbers change on every call. Questions are not
/// fixed text, so a repeat makes the child recall the method, not the answer.
class QuestionTemplate {
  const QuestionTemplate({
    required this.id,
    required this.topic,
    required this.difficulty,
    required this.build,
    this.teacherApproved = false,
  });

  final String id;

  /// Used to find another question on the same topic after a mistake.
  final String topic;
  final Difficulty difficulty;
  final Question Function(Random random) build;

  /// A question is a draft until a teacher approves it.
  final bool teacherApproved;
}

class Castle {
  const Castle({
    required this.id,
    required this.name,
    required this.region,
    required this.unit,
    required this.templates,
    required this.riddle,
    required this.before,
    required this.after,
    this.villagers = 20,
  });

  final String id;
  final String name;
  final String region;

  /// Unit name in the curriculum.
  final String unit;
  final List<QuestionTemplate> templates;

  /// The final riddle at the gate.
  final Question Function(Random random) riddle;

  /// What Mürekkep says at camp before and after the castle is freed.
  final String before;
  final String after;

  /// How many villagers join the army when the castle is freed.
  final int villagers;
}
