import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/content/exam_plan.dart';
import 'package:sis_diyari/content/experiments.dart';
import 'package:sis_diyari/content/lessons.dart';
import 'package:sis_diyari/data/progress_store.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/week_quest.dart';
import 'package:sis_diyari/main.dart';
import 'package:sis_diyari/ui/duel_view.dart';
import 'package:sis_diyari/ui/lab_screen.dart';
import 'package:sis_diyari/ui/theme.dart';

int day(int year, int month, int day) => dayNumber(DateTime(year, month, day));

void phone(WidgetTester tester, Size size, [double text = 1]) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    ..textScaleFactorTestValue = text
    ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Progress again(Progress progress) => Progress.fromJson(
  jsonDecode(jsonEncode(progress.toJson())) as Map<String, Object?>,
);

void main() {
  test('the school year moves up each summer and stops at eight', () {
    final start = Progress(grade: 5, gradeSince: day(2026, 12, 31));
    expect(start.gradeOn(day(2027, 6, 30)), 5);
    expect(start.gradeOn(day(2027, 7, 1)), 6);
    expect(start.gradeOn(day(2028, 5, 1)), 6);
    expect(start.gradeOn(day(2028, 9, 1)), 7);
    expect(start.gradeOn(day(2040, 9, 1)), 8);
    // A clock that is set back changes nothing.
    expect(start.gradeOn(day(2020, 1, 1)), 5);
    expect(const Progress(grade: 6).gradeOn(day(2040, 1, 1)), 6);
    expect(again(start).gradeSince, start.gradeSince);
    expect(start.restarted().gradeSince, start.gradeSince);
  });

  for (final keep in [true, false]) {
    testWidgets('a new school year is announced, right: $keep', (tester) async {
      phone(tester, const Size(568, 320));
      final store = ProgressStore(
        Progress(
          grade: 5,
          gold: 40,
          storySeen: true,
          gradeSince: day(2027, 1, 5),
        ),
      )..today = () => day(2027, 9, 10);
      await tester.pumpWidget(SisDiyariApp(store: store));
      await tester.pumpAndSettle();
      expect(find.text('Artık 6. sınıfsın!'), findsOneWidget);
      if (keep) {
        await tapOn(tester, find.text('Yeni diyara!'));
      } else {
        await tapOn(tester, find.text('Sınıfım bu değil'));
        await tapOn(tester, find.text('5.'));
      }
      expect(store.value.grade, keep ? 6 : 5);
      expect(store.value.gold, 40);
      expect(store.value.gradeSince, day(2027, 9, 10));
    });
  }

  test('an exam has twenty questions and every topic it can hold', () {
    for (final grade in Progress.grades) {
      final first = Progress(grade: grade);
      final all = Progress(
        grade: grade,
        castles: {
          for (final castle in castlesOf(grade))
            castle.id: const CastleProgress(securedRegions: 9, bestStars: 1),
        },
      );
      for (var seed = 0; seed < 20; seed++) {
        final short = examTasks(first, Random(seed));
        expect(short, hasLength(20));
        expect({for (final (topic, _) in short) topic}, hasLength(12));
        final long = examTasks(all, Random(seed));
        expect({for (final (topic, _) in long) topic}, hasLength(20));
      }
    }
  });

  test('training asks most about what goes worst', () {
    final topics = topicsOf(6);
    final weak = topics[3];
    final progress = Progress(
      grade: 6,
      topics: {
        for (final topic in topics)
          Progress.topicKey(topic.castle.id, topic.name): TopicRecord(
            right: topic == weak ? 0 : 10,
            asked: 10,
          ),
      },
    );
    final counts = <Topic, int>{};
    for (var seed = 0; seed < 200; seed++) {
      final tasks = trainingTasks(progress, Random(seed));
      expect(tasks, hasLength(trainingLength));
      for (final (i, (topic, _)) in tasks.indexed) {
        counts[topic] = (counts[topic] ?? 0) + 1;
        if (i > 0) expect(topic, isNot(tasks[i - 1].$1));
      }
    }
    for (final topic in topics) {
      if (topic != weak) expect(counts[weak], greaterThan(counts[topic]!));
    }
  });

  test('the quest of the week runs from Monday, pays once and is saved', () {
    // 4 January 2027 is a Monday.
    final monday = day(2027, 1, 4);
    expect(WeekQuest.numberOf(monday), WeekQuest.numberOf(monday - 1) + 1);
    expect(WeekQuest.numberOf(monday), WeekQuest.numberOf(monday + 6));
    expect(WeekQuest.daysLeft(monday), 7);
    expect(WeekQuest.daysLeft(monday + 6), 1);
    for (var week = 0; week < 60; week++) {
      final goals = const Progress(grade: 5)
          .startWeek(monday + 7 * week)
          .week!
          .starts
          .keys;
      expect(goals, hasLength(3));
      expect(goals, contains(Goal.answers));
      expect(goals.every((goal) => goal.needs == null), isTrue);
    }

    var progress = const Progress(
      grade: 5,
      counts: {Count.right: 100},
    ).startWeek(monday);
    expect(progress.week!.isDone(progress), isFalse);
    progress = progress.copyWith(
      counts: {for (final count in Count.values) count: 200},
      castles: {'a': const CastleProgress(securedRegions: 9)},
    );
    progress = again(progress.startWeek(monday + 3));
    expect(progress.week!.isDone(progress), isTrue);
    final paid = progress.claimWeek();
    expect(paid.gold, progress.gold + WeekQuest.gold);
    expect(paid.farm.crates, progress.farm.crates + 1);
    expect(paid.claimWeek, throwsStateError);
    expect(again(paid).week!.claimed, isTrue);
    expect(paid.startWeek(monday + 7).week!.claimed, isFalse);
  });

  test('every experiment can be done, and not from the start', () {
    for (final kind in ExperimentKind.values) {
      for (var seed = 0; seed < 300; seed++) {
        final e = experimentFor(kind, Random(seed));
        expect(e.target, inInclusiveRange(e.least, e.most));
        expect(e.start, isNot(e.target));
        expect({e.answer, ...e.traps}, hasLength(3));
        if (kind == ExperimentKind.lever) {
          expect(e.load * e.arm, e.weight * e.target);
        }
      }
    }
    expect(
      [for (var v = 2; v <= 6; v++) Experiment.shadowOf(v)],
      [60, 40, 30, 24, 20],
    );
  });

  for (final (size, text) in const [
    (Size(844, 390), 1.0),
    (Size(568, 320), 1.3),
  ]) {
    testWidgets('all experiments in the laboratory, $size', (tester) async {
      phone(tester, size, text);
      final store = ProgressStore(
        const Progress(grade: 6, buildings: {Building.lab}),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: LabScreen(store: store),
        ),
      );
      for (final (i, kind) in ExperimentKind.values.indexed) {
        await tapOn(tester, find.text(kind.label));
        for (var turn = 0; find.text('Tamam').evaluate().isNotEmpty; turn++) {
          expect(turn, lessThan(12));
          await tapOn(tester, find.text('Tamam'));
          if (find.text('Tamam').evaluate().isEmpty) break;
          final more = find.byIcon(Icons.add_rounded);
          final less = find.byIcon(Icons.remove_rounded);
          final up = tester
              .widget<IconButton>(
                find.ancestor(of: more, matching: find.byType(IconButton)),
              )
              .onPressed;
          // The start is at one end, so one direction leads to the goal.
          if (turn == 0) _up = up != null;
          await tapOn(tester, _up ? more : less);
        }
        final answer = {
          for (var seed = 0; seed < 60; seed++)
            experimentFor(kind, Random(seed)).answer,
        }.firstWhere((a) => find.text(a).evaluate().isNotEmpty);
        await tapOn(tester, find.text(answer));
        expect(store.value.countOf(Count.experiments), i + 1);
        expect(store.value.gold, (i + 1) * (6 + Progress.discoveryGold));
        await tapOn(tester, find.text('Yeni deney'));
      }
    });

    testWidgets('quests and training that goes on, $size', (tester) async {
      phone(tester, size, text);
      final store = ProgressStore(const Progress(grade: 8, storySeen: true));
      await tester.pumpWidget(SisDiyariApp(store: store));
      await tapOn(tester, find.text('Görevler'));
      expect(find.text('Haftalık görev'), findsOneWidget);
      expect(find.text(Goal.answers.label), findsOneWidget);
      await tapOn(tester, find.text('Antrenman'));
      for (var round = 0; round < 2; round++) {
        for (var i = 0; i < trainingLength; i++) {
          final duel = tester.widget<DuelView>(find.byType(DuelView));
          duel.onAnswered!(duel.battle.answer(duel.battle.question!.answer));
          duel.onWon();
          await tester.pumpAndSettle();
        }
        expect(find.text('10 soruda 10 doğru'), findsOneWidget);
        expect(store.value.gold, 10 * (round + 1));
        if (round == 0) await tapOn(tester, find.text('10 soru daha'));
      }
      expect(store.value.exams, isEmpty);
      await tapOn(tester, find.text('Görevlere dön'));
      expect(find.text('20/30'), findsOneWidget);
    });
  }
}

var _up = true;
