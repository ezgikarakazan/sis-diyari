import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/content/drills.dart';
import 'package:sis_diyari/content/gears.dart';
import 'package:sis_diyari/content/lessons.dart';
import 'package:sis_diyari/content/readings.dart';
import 'package:sis_diyari/content/sharing.dart';
import 'package:sis_diyari/data/progress_store.dart';
import 'package:sis_diyari/domain/farm.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/ui/barracks_screen.dart';
import 'package:sis_diyari/ui/canteen_screen.dart';
import 'package:sis_diyari/ui/duel_view.dart';
import 'package:sis_diyari/ui/library_screen.dart';
import 'package:sis_diyari/ui/mill_screen.dart';
import 'package:sis_diyari/ui/reading_screen.dart';
import 'package:sis_diyari/ui/theme.dart';

Future<void> show(
  WidgetTester tester,
  Widget screen, {
  Size size = const Size(844, 390),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: screen));
  await tester.pumpAndSettle();
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('drills, meals and gears always work out', () {
    for (final grade in Progress.grades) {
      final random = Random(grade);
      final ways = <String>{};
      for (var i = 0; i < 1500; i++) {
        final drill = drillFor(grade, random);
        expect(drill.targets.toSet(), hasLength(4), reason: drill.text);
        expect(drill.targets, contains(drill.answer));

        final meal = sharingFor(grade, random);
        expect(meal.total, lessThanOrEqualTo(24));
        expect(meal.first, inExclusiveRange(0, meal.total), reason: meal.text);
        expect(meal.solution, contains('${meal.first}'));

        final task = gearTaskFor(grade, random);
        expect(task.turns, inInclusiveRange(1, MillScreen.most));
        expect(task.big * task.turns % task.small, 0);
        expect(gearSizes, containsAll([task.big, task.small]));
        ways.add(task.text);
      }
      expect(ways.length, greaterThan(2), reason: '$grade');
    }
  });

  test('every text has questions with four different answers', () {
    expect({for (final r in readings) r.id}, hasLength(readings.length));
    for (final grade in Progress.grades) {
      expect(readingsOf(grade), hasLength(2));
    }
    for (final reading in readings) {
      expect(reading.questions, hasLength(3));
      for (final q in reading.questions) {
        expect({q.answer, ...q.traps}, hasLength(4), reason: q.prompt);
      }
    }
  });

  test('what was read is saved and pays once', () {
    var progress = const Progress(grade: 5).finishReading('a', 2);
    expect(progress.gold, 2 * Progress.readingGold);
    progress = progress.finishReading('a', 3);
    expect(progress.gold, 2 * Progress.readingGold);
    final again = Progress.fromJson(
      jsonDecode(jsonEncode(progress.toJson())) as Map<String, Object?>,
    );
    expect(again.read, {'a'});
  });

  testWidgets('the library shows every topic and opens one', (tester) async {
    final topics = allTopicsOf(6);
    final store = ProgressStore(
      Progress(
        grade: 6,
        castles: {
          for (final castle in castlesOf(6))
            castle.id: const CastleProgress(securedRegions: 9, bestStars: 3),
        },
        pages: [
          FoggyPage(
            castleId: topics[2].castle.id,
            topic: topics[2].name,
            due: 0,
            lostGold: 0,
          ),
        ],
      ),
    );
    await show(tester, LibraryScreen(store: store));
    for (final topic in topics) {
      expect(
        find.bySemanticsLabel(RegExp('^${RegExp.escape(topic.name)}, ')),
        findsOneWidget,
      );
    }
    await tapOn(tester, find.bySemanticsLabel('${topics[2].name}, sisli'));
    expect(find.text('Aydınlat'), findsOneWidget);
    await tapOn(
      tester,
      find.bySemanticsLabel('${topics[4].name}, henüz az soru'),
    );
    await tapOn(tester, find.text('Soru çöz'));
    final battle = tester.widget<DuelView>(find.byType(DuelView)).battle;
    expect(battle.topic, topics[4].name);
  });

  testWidgets('a text is read and its questions answered', (tester) async {
    final store = ProgressStore(const Progress(grade: 7));
    await show(tester, ReadingScreen(store: store, random: Random(2)));
    final reading = readingsOf(7).first;
    await tapOn(tester, find.text(reading.title));
    await tapOn(tester, find.text('Okudum'));
    for (final (i, q) in reading.questions.indexed) {
      // The first question goes wrong once.
      if (i == 0) {
        await tapOn(tester, find.text(q.traps.first));
        expect(find.text('İpucu: ${q.hint}'), findsOneWidget);
      }
      await tapOn(tester, find.text(q.answer));
      await tapOn(tester, find.text('Devam'));
    }
    expect(find.text('3 soruda 2 doğru'), findsOneWidget);
    expect(store.value.gold, 2 * Progress.readingGold);
    expect(store.value.read, {reading.id});
  });

  testWidgets('a drill at the shooting range', (tester) async {
    final store = ProgressStore(
      const Progress(grade: 8, buildings: {Building.barracks}),
    );
    await show(tester, BarracksScreen(store: store, random: Random(9)));
    await tapOn(tester, find.bySemanticsLabel('Okçu'));
    expect(find.textContaining('Okçu: '), findsOneWidget);
    await tapOn(tester, find.bySemanticsLabel('Mühendis, henüz gelmedi'));
    expect(find.textContaining('3. seviyeye'), findsOneWidget);
    await tapOn(tester, find.bySemanticsLabel('Talim yap'));
    // Shoots at every target until the right one is hit.
    for (var tries = 0; tries < 40; tries++) {
      final open = find.bySemanticsLabel(RegExp('^Hedef '));
      if (open.evaluate().isEmpty) break;
      await tapOn(tester, open.at(tries % 4));
    }
    expect(find.textContaining('8 atışın'), findsOneWidget);
    expect(store.value.countOf(Count.drills), 1);
    expect(store.value.gold, lessThanOrEqualTo(8));
  });

  for (final grade in Progress.grades) {
    testWidgets('year $grade: bread is shared out', (tester) async {
      final store = ProgressStore(
        Progress(
          grade: grade,
          buildings: const {Building.canteen},
          farm: const Farm(goods: {Good.carrot: Building.mealFood}),
        ),
      );
      final meal = sharingFor(grade, Random(grade));
      await show(
        tester,
        CanteenScreen(store: store, random: Random(grade)),
        size: const Size(667, 375),
      );
      expect(find.text(meal.text), findsOneWidget);
      for (final (name, count) in [
        ('Mavi masa', meal.first),
        ('Turuncu masa', meal.total - meal.first),
      ]) {
        for (var i = 0; i < count ~/ 5; i++) {
          await tapOn(tester, find.bySemanticsLabel('$name: 5 ekmek koy'));
        }
        for (var i = 0; i < count % 5; i++) {
          await tapOn(tester, find.bySemanticsLabel('$name: 1 ekmek koy'));
        }
      }
      await tapOn(tester, find.text('Sofrayı kur'));
      expect(
        store.value.army,
        const Progress().army +
            Building.canteen.perks.first +
            Progress.fairMeal,
      );
      expect(store.value.canServe, isFalse);
    });

    testWidgets('year $grade: the gears are turned', (tester) async {
      final store = ProgressStore(
        Progress(grade: grade, buildings: const {Building.mill}),
      );
      final task = gearTaskFor(grade, Random(grade));
      await show(
        tester,
        MillScreen(store: store, random: Random(grade)),
        size: const Size(667, 375),
      );
      for (var i = 0; i < task.turns; i++) {
        await tapOn(tester, find.byTooltip('Bir tur ileri'));
      }
      await tapOn(tester, find.text('Değirmeni çalıştır'));
      expect(store.value.gold, Progress.gearGold);
      await tapOn(tester, find.text('Yeni çark'));
      expect(find.text('Büyük: 0 tur'), findsOneWidget);
    });
  }

  testWidgets('the big gear follows a finger', (tester) async {
    final store = ProgressStore(const Progress(grade: 5));
    await show(tester, MillScreen(store: store, random: Random(1)));
    final centre = tester.getCenter(find.bySemanticsLabel('Büyük çark, 0 tur'));
    final finger = await tester.startGesture(centre + const Offset(40, 0));
    for (var i = 1; i <= 25; i++) {
      final angle = i * 2 * pi / 12;
      await finger.moveTo(centre + Offset(cos(angle), sin(angle)) * 40);
      await tester.pump();
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('Büyük: 2 tur'), findsOneWidget);
  });

  testWidgets('rooms fit small screens and large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const progress = Progress(
      grade: 8,
      buildings: {Building.library, Building.canteen},
      farm: Farm(goods: {Good.carrot: 9}),
    );
    for (final size in const [Size(568, 320), Size(1366, 1024)]) {
      for (final screen in [
        LibraryScreen(store: ProgressStore(progress)),
        ReadingScreen(store: ProgressStore(progress)),
        BarracksScreen(store: ProgressStore(progress)),
        CanteenScreen(store: ProgressStore(progress)),
        MillScreen(store: ProgressStore(progress)),
      ]) {
        await show(tester, screen, size: size);
        expect(tester.takeException(), isNull, reason: '$screen $size');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
