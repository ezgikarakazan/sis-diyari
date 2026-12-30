import 'dart:math';

/// The difficulty the child picks every turn.
enum Difficulty {
  easy('Kolay', power: 2, gold: 2),
  medium('Orta', power: 3, gold: 3),
  hard('Zor', power: 4, gold: 5);

  const Difficulty(this.label, {required this.power, required this.gold});

  final String label;

  /// How much fog a correct first try takes from the guardian.
  final int power;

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
    this.effort = 0,
    this.word,
  }) : choices = List.unmodifiable(choices),
       slots = const [] {
    if (choices.toSet().length != choices.length) {
      throw ArgumentError('Choices must all differ: $choices');
    }
    if (!choices.contains(answer)) {
      throw ArgumentError('The answer is missing from the choices: $answer');
    }
  }

  /// Pieces are placed into slots. [pairs] maps every slot, in order, to the
  /// piece that belongs there; [shuffled] is how the pieces are laid out.
  Question.arrange({
    required this.scene,
    required this.prompt,
    required Map<String, String> pairs,
    required List<String> shuffled,
    required this.hint,
    required this.solution,
    this.effort = 0,
  }) : slots = List.unmodifiable(pairs.keys),
       choices = List.unmodifiable(shuffled),
       answer = pairs.values.join(separator),
       hintBar = null,
       word = null,
       lock = false {
    if (shuffled.toSet().length != pairs.length ||
        !shuffled.toSet().containsAll(pairs.values)) {
      throw ArgumentError('Pieces and slots do not match: $pairs $shuffled');
    }
  }

  static const separator = '|';

  /// The story sentence. A question should be part of the scene.
  final String scene;
  final String prompt;
  final String answer;
  final List<String> choices;

  /// Labels of the slots when pieces are arranged, otherwise empty.
  final List<String> slots;

  /// The hint Mürekkep gives after the first mistake.
  final String hint;

  /// The short solution shown after the second mistake.
  final String solution;

  /// The drawing shown with the hint.
  final HintBar? hintBar;

  /// When true, a two-digit lock is turned instead of picking a choice.
  final bool lock;

  /// How demanding this question is among those from the same template. Only
  /// the order matters, not the size.
  final int effort;

  /// The word or saying a right answer adds to the word book.
  final String? word;

  bool get arranged => slots.isNotEmpty;

  /// Whether one of the choices is simply tapped.
  bool get chosen => !lock && !arranged;

  /// The answer as it is read out to the player.
  String get answerText {
    if (!arranged) return answer;
    final pieces = answer.split(separator);
    return [
      for (final (i, piece) in pieces.indexed)
        if (int.tryParse(slots[i]) == null) '${slots[i]} – $piece' else piece,
    ].join(', ');
  }
}

/// A page of the word book: an idiom, a proverb or a word, and its meaning.
typedef WordNote = ({String word, String meaning});

/// A question pattern whose numbers change on every call. Questions are not
/// fixed text, so a repeat makes the child recall the method, not the answer.
class QuestionTemplate {
  const QuestionTemplate({
    required this.id,
    required this.topic,
    required this.difficulty,
    required this.build,
    this.notes = const [],
    this.teacherApproved = false,
  });

  final String id;

  /// Used to find another question on the same topic after a mistake.
  final String topic;
  final Difficulty difficulty;
  final Question Function(Random random) build;

  /// Every word these questions can add to the word book.
  final List<WordNote> notes;

  /// A question is a draft until a teacher approves it.
  final bool teacherApproved;
}

class Castle {
  const Castle({
    required this.id,
    required this.grade,
    required this.map,
    required this.name,
    required this.region,
    required this.unit,
    required this.templates,
    required this.riddle,
    required this.before,
    required this.after,
    this.villagers = 20,
    this.homes = const {},
  });

  final String id;

  /// The school year its questions belong to.
  final int grade;

  /// Name of the map this castle stands on.
  final String map;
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

  /// For a castle that borrows its questions: the castle each topic is from.
  final Map<String, String> homes;

  /// The castle whose record a topic belongs to.
  String homeOf(String topic) => homes[topic] ?? id;
}
