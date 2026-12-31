import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/content/class_plan.dart';
import 'package:sis_diyari/content/lessons.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';
import 'package:sis_diyari/ui/maps/maps.dart';

Progress _freed(Iterable<Castle> castles) => Progress(
  grade: castles.first.grade,
  castles: {
    for (final castle in castles)
      castle.id: const CastleProgress(securedRegions: 9, bestStars: 2),
  },
);

void main() {
  for (final grade in Progress.grades) {
    test('year $grade: castles open chapter by chapter', () {
      final four = castlesOf(grade);
      final seven = subjectCastlesOf(grade);
      expect(seven.map(subjectOf).toSet(), hasLength(5));
      expect(openCastles(Progress(grade: grade)), four);
      expect(openCastles(_freed(four.take(3))), four);
      expect(openCastles(_freed(four)), seven);
      expect(openCastles(_freed(seven)), [...seven, harbourOf(grade)]);
      expect(openSubjects(_freed(seven)), seven);
      // A harbour freed before the English castle came stays on the map.
      expect(openCastles(_freed([...seven.take(6), harbourOf(grade)])), [
        ...seven,
        harbourOf(grade),
      ]);
      expect(openTopics(_freed(four)), hasLength(21));
      for (final castle in [...seven, harbourOf(grade)]) {
        expect(castleMaps, contains(castle.map));
        expect(castleById(castle.id), same(castle));
      }
    });

    test('year $grade: the harbour has every topic and credits its castle', () {
      final harbour = harbourOf(grade);
      final topics = allTopicsOf(grade);
      expect(topics.map((t) => t.name).toSet(), hasLength(21));
      expect(harbour.templates.map((t) => t.topic).toSet(), hasLength(21));
      for (final topic in topics) {
        expect(harbour.homeOf(topic.name), topic.castle.id);
      }
    });

    test('year $grade: a class code brings back the same test', () {
      for (var seed = 0; seed < 400; seed++) {
        final random = Random(seed);
        final plan = ClassPlan(
          grade: grade,
          topics: {
            random.nextInt(21),
            for (var i = 0; i < 21; i++)
              if (random.nextBool()) i,
          },
          count: ClassPlan.counts[random.nextInt(3)],
          seed: random.nextInt(ClassPlan.seeds),
        );
        final code = plan.code;
        expect(code, hasLength(ClassPlan.length));
        final read = ClassPlan.read(code)!;
        expect(read.grade, grade);
        expect(read.topics, plan.topics);
        expect(read.count, plan.count);
        expect(read.seed, plan.seed);
        expect(read.questions, plan.questions);
        expect(read.questions, hasLength(plan.count));
      }
    });
  }

  test('a slip in a class code never opens another test', () {
    final code = const ClassPlan(
      grade: 6,
      topics: {0, 4, 17},
      count: 12,
      seed: 7,
    ).code;
    for (var i = 0; i < code.length; i++) {
      for (final letter in ClassPlan.letters.split('')) {
        if (letter == code[i]) continue;
        expect(ClassPlan.read(code.replaceRange(i, i + 1, letter)), isNull);
      }
      if (i > 0 && code[i] != code[i - 1]) {
        final swapped = code.replaceRange(i - 1, i + 1, code[i] + code[i - 1]);
        expect(ClassPlan.read(swapped), isNull);
      }
    }
    expect(ClassPlan.read(''), isNull);
    expect(ClassPlan.read('ABC'), isNull);
  });

  test('the same code asks the same questions, choices included', () {
    const plan = ClassPlan(grade: 7, topics: {1, 8, 13}, count: 6, seed: 5);
    List<Question> ask(Progress player) => [
      for (final (turn, (topic, level)) in plan.questions.indexed)
        (player.startExamQuestion(
          topic.castle,
          topic.name,
          random: plan.randomFor(turn),
        )..choose(level)).question!,
    ];
    final first = ask(const Progress(grade: 7));
    final second = ask(
      const Progress(
        grade: 5,
        gold: 90,
        recent: [true, true, true, true, true],
      ),
    );
    for (final (i, q) in first.indexed) {
      expect(second[i].scene, q.scene);
      expect(second[i].choices, q.choices);
      expect(second[i].answer, q.answer);
    }
  });
}
