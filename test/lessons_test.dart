import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/lessons.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';

void main() {
  test('every topic can be taught at every level', () {
    final random = Random(5);
    for (final grade in Progress.grades) {
      expect(topicsOf(grade), hasLength(12));
      for (final topic in topicsOf(grade)) {
        for (final level in Difficulty.values) {
          for (var i = 0; i < 8; i++) {
            final lesson = lessonOn(topic, level, random);
            final question = lesson.question;
            expect(question.choices, contains(lesson.claim));
            expect(lesson.tips.toSet(), hasLength(3), reason: topic.name);
            expect(lesson.tips, contains(question.hint));
            expect(lesson.others, hasLength(question.choices.length - 1));
          }
        }
      }
    }
  });

  test('topics that are known least are taught first', () {
    final topics = topicsOf(6);
    final progress = Progress(
      grade: 6,
      topics: {
        for (final (i, topic) in topics.indexed)
          Progress.topicKey(topic.castle.id, topic.name): TopicRecord(
            right: i == 7 ? 0 : 5,
            asked: 5,
          ),
      },
    );
    expect(topicsToTeach(progress, Random(1)).first, topics[7]);
    expect(topicsToTeach(progress, Random(1)), hasLength(3));
  });
}
