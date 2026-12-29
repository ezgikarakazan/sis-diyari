import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sis_diyari/audio/game_audio.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/content/word_castle.dart';
import 'package:sis_diyari/data/progress_store.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';
import 'package:sis_diyari/main.dart';
import 'package:sis_diyari/ui/arrange_board.dart';
import 'package:sis_diyari/ui/battle_screen.dart';
import 'package:sis_diyari/ui/duel_view.dart';
import 'package:sis_diyari/ui/theme.dart';

/// Scenes never stop moving, so motion is turned off in tests.
void stopMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// Records what was played.
class RecordedAudio extends GameAudio {
  final sounds = <Sfx>[];
  final tracks = <Music?>[];

  @override
  void play(Sfx sound) => sounds.add(sound);

  @override
  void music(Music? track) => tracks.add(track);
}

/// Scrolls to [target] if needed, then taps it.
Future<void> tapOn(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Answers the question on screen the way a player would.
Future<void> reply(
  WidgetTester tester,
  Battle battle, {
  bool right = true,
}) async {
  final q = battle.question!;
  if (!q.arranged) {
    await tapOn(
      tester,
      find.text(
        right
            ? q.answer
            : q.choices.firstWhere(
                (c) => c != q.answer && !battle.wrongChoices.contains(c),
              ),
      ),
    );
    return;
  }
  var pieces = q.answer.split(Question.separator);
  if (!right) {
    pieces =
        [
          for (final a in q.choices) [a, ...q.choices.where((c) => c != a)],
        ].firstWhere(
          (p) =>
              p.join(Question.separator) != q.answer &&
              !battle.wrongChoices.contains(p.join(Question.separator)),
        );
  }
  // Give back what an earlier try left in the slots.
  for (final back in find.byIcon(Icons.undo_rounded).evaluate().toList()) {
    expect(back, isNotNull);
    await tapOn(tester, find.byIcon(Icons.undo_rounded).first);
  }
  for (final piece in pieces) {
    await tapOn(tester, find.text(piece));
  }
  await tapOn(tester, find.text('Tamam'));
}

/// Opens the fight if needed, then picks a blow.
Future<void> choose(WidgetTester tester, String level) async {
  for (final text in ['Muhafızla savaş', 'Savaşa devam']) {
    if (find.text(text).evaluate().isNotEmpty) {
      await tapOn(tester, find.text(text));
    }
  }
  await tapOn(tester, find.text(level));
}

/// Dials the riddle's answer into the lock and tries it.
Future<void> unlock(WidgetTester tester, Battle battle) async {
  for (final (i, name) in ['Onlar', 'Birler'].indexed) {
    for (var n = 0; n < int.parse(battle.question!.answer[i]); n++) {
      await tapOn(tester, find.byKey(ValueKey('$name basamağı artır')));
    }
  }
  await tapOn(tester, find.text('Kilidi dene'));
}

void phone(WidgetTester tester, {double text = 1, Size? size}) {
  tester.view
    ..physicalSize = size ?? const Size(568, 320)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  setUp(() => GameAudio.instance = GameAudio());

  testWidgets('story ends, battle starts from camp and a question opens', (
    tester,
  ) async {
    stopMotion(tester);
    await tester.pumpWidget(
      SisDiyariApp(store: ProgressStore(const Progress(grade: 5))),
    );
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('on köylü'), findsOneWidget);
    await tester.tap(find.text('Yola çık!'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Haritayı aç'));
    await tester.pumpAndSettle();
    await choose(tester, 'Kolay');
    expect(find.textContaining('?'), findsWidgets);
  });

  testWidgets('story can be skipped', (tester) async {
    stopMotion(tester);
    await tester.pumpWidget(
      SisDiyariApp(store: ProgressStore(const Progress(grade: 5))),
    );
    await tester.tap(find.text('Atla'));
    await tester.pumpAndSettle();
    expect(find.text('5. Diyar, Son Kamp'), findsOneWidget);
  });

  testWidgets('a full battle is playable on a small screen with large text', (
    tester,
  ) async {
    stopMotion(tester);
    tester.view
      ..physicalSize = const Size(568, 320)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final battle = Battle(castle: fractionCastle, gold: 0, random: Random(3));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: BattleScreen(battle: battle),
      ),
    );

    // Miss one question twice to see the solution.
    await choose(tester, 'Orta');
    for (var i = 0; i < 2; i++) {
      await reply(tester, battle, right: false);
    }
    expect(battle.phase, BattlePhase.solution);
    await tapOn(tester, find.text('Anladım'));
    expect(battle.shields, 2);

    while (!battle.atGate) {
      await choose(tester, 'Zor');
      await reply(tester, battle);
    }
    await tapOn(tester, find.text('Kapıdaki bilmeceyi dinle'));
    await unlock(tester, battle);
    expect(find.text('Kesir Köprüsü kurtuldu!'), findsOneWidget);
    expect(battle.stars, 3);
  });

  testWidgets('a blow, then the charge: sounds in order, once each', (
    tester,
  ) async {
    phone(tester, size: const Size(844, 390));
    final audio = RecordedAudio();
    GameAudio.instance = audio;
    final battle = Battle(
      castle: fractionCastle,
      gold: 0,
      siege: const Siege(hits: 9),
      random: Random(3),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: BattleScreen(battle: battle),
      ),
    );
    Future<void> wait(double seconds) async {
      for (var i = 0; i < seconds * 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.tap(find.text('Savaşa devam'));
    await wait(2);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Orta'));
      await wait(2);
      expect(find.text('Orta'), findsNothing);
      await tester.tap(find.text(battle.question!.answer));
      await wait(2);
      // Nothing starts until the light is pushed far enough.
      final light = find.bySemanticsLabel('Orduyu ileri sür');
      await tester.drag(light, const Offset(60, 0));
      await wait(1);
      expect(light, findsOneWidget);
      await tester.drag(light, const Offset(300, 0));
      // The army wins even when nobody wipes the fog away.
      await wait(i == 0 ? 14 : 16);
    }
    expect(audio.sounds, [
      Sfx.tap,
      // After the first answer the army fights, but the guardian still stands.
      Sfx.tap, Sfx.select, Sfx.correct,
      Sfx.arrow, Sfx.charge, Sfx.clash, Sfx.clash,
      // The second one brings the charge.
      Sfx.tap, Sfx.select, Sfx.correct,
      Sfx.horn, Sfx.charge, Sfx.clash, Sfx.victory,
      Sfx.coins, Sfx.march, Sfx.region,
    ]);
    expect(audio.tracks, [Music.map, Music.question, null, Music.map]);
    expect(battle.steps, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the first start asks for the school year', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore();
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('7.'));
    expect(store.value.grade, 7);
    await tapOn(tester, find.text('Atla'));
    expect(find.text('7. Diyar, Son Kamp'), findsOneWidget);
    expect(find.text('Sıfırın Geçidi'), findsOneWidget);

    // It can be changed later, and nothing is lost.
    store.update((now) => now.copyWith(gold: 33));
    await tapOn(tester, find.text('7. sınıf'));
    await tapOn(tester, find.text('8.'));
    expect(find.text('8. Diyar, Son Kamp'), findsOneWidget);
    expect(find.text('Kuvvet Geçidi'), findsOneWidget);
    expect(store.value.gold, 33);
  });

  testWidgets('a retreat can be followed by another try', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final battle = Battle(
      castle: wordCastle,
      gold: 9,
      siege: const Siege(regions: 3, hits: 6, shields: 1),
      random: Random(4),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: BattleScreen(battle: battle),
      ),
    );
    await choose(tester, 'Kolay');
    await reply(tester, battle, right: false);
    await reply(tester, battle, right: false);
    await tapOn(tester, find.text('Anladım'));
    expect(find.textContaining('geri çekildik'), findsOneWidget);
    await tapOn(tester, find.text('Yeniden dene'));
    expect((battle.steps, battle.shields), (3, 3));
    await choose(tester, 'Kolay');
    await reply(tester, battle);
    expect(battle.guardianLeft, 13);
  });

  testWidgets('the sound button mutes and unmutes', (tester) async {
    stopMotion(tester);
    await tester.pumpWidget(
      SisDiyariApp(store: ProgressStore(const Progress(grade: 5))),
    );
    await tester.tap(find.byTooltip('Sesi kapat'));
    await tester.pumpAndSettle();
    expect(GameAudio.instance.muted.value, isTrue);
    await tester.tap(find.byTooltip('Sesi aç'));
    await tester.pumpAndSettle();
    expect(GameAudio.instance.muted.value, isFalse);
  });

  testWidgets('a returning player skips the story and keeps the army', (
    tester,
  ) async {
    stopMotion(tester);
    final store = ProgressStore(
      const Progress(grade: 5, gold: 42, army: 60, storySeen: true),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    expect(find.text('Ordu: 60 asker    Altın: 42'), findsOneWidget);
  });

  testWidgets('every answer is saved, even if the battle is left early', (
    tester,
  ) async {
    stopMotion(tester);
    final store = ProgressStore(const Progress(grade: 5, storySeen: true));
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tester.tap(find.text('Haritayı aç'));
    await tester.pumpAndSettle();
    final battle = tester
        .widget<BattleScreen>(find.byType(BattleScreen))
        .battle;
    for (var i = 0; i < 5; i++) {
      await choose(tester, 'Zor');
      await reply(tester, battle);
    }
    expect((store.value.gold, store.value.army), (40, 20));
    expect(store.value.castle(fractionCastle.id).securedRegions, 1);

    await tester.tap(find.byTooltip('Kampa dön'));
    await tester.pumpAndSettle();
    expect(find.text('Ordu: 20 asker    Altın: 40'), findsOneWidget);
    await tapOn(tester, find.text('Kuşatmaya devam'));
    final later = tester.widget<BattleScreen>(find.byType(BattleScreen)).battle;
    expect((later.steps, later.guardianLeft), (1, 11));
  });

  testWidgets('starting over asks first, then plays the story again', (
    tester,
  ) async {
    stopMotion(tester);
    final store = ProgressStore(
      const Progress(grade: 5, army: 90, storySeen: true),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));

    Future<void> tapText(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tapText('Baştan başla');
    await tapText('Vazgeç');
    expect(store.value.army, 90);
    await tapText('Baştan başla');
    await tapText('Sil ve baştan başla');
    expect(store.value.army, BattleRules.startingArmy);
    expect(find.text('Devam'), findsOneWidget);
  });

  testWidgets('the mute setting is remembered', (tester) async {
    stopMotion(tester);
    final store = ProgressStore(const Progress(grade: 5, storySeen: true));
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tester.tap(find.byTooltip('Sesi kapat'));
    expect(store.value.muted, isTrue);
  });

  testWidgets('freeing a castle leads on to the next one', (tester) async {
    stopMotion(tester);
    final store = ProgressStore(
      Progress(
        grade: 5,
        storySeen: true,
        castles: {
          fractionCastle.id: const CastleProgress(
            securedRegions: 9,
            bestStars: 3,
          ),
        },
      ),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    expect(find.text(wordCastle.name), findsOneWidget);
    await tester.tap(find.byTooltip('Önceki kale'));
    await tester.pumpAndSettle();
    expect(find.text(fractionCastle.name), findsOneWidget);
  });

  testWidgets('every castle fits a small screen with large text', (
    tester,
  ) async {
    stopMotion(tester);
    tester.view
      ..physicalSize = const Size(568, 320)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (var seed = 0; seed < castles.length * 6; seed++) {
      final battle = Battle(
        castle: castles[seed % castles.length],
        gold: 0,
        units: Unit.values.toSet(),
        random: Random(seed),
      );
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(seed),
          theme: buildTheme(),
          home: BattleScreen(battle: battle),
        ),
      );
      await choose(tester, Difficulty.values[seed ~/ castles.length % 3].label);
      await reply(tester, battle, right: false);
      expect(battle.hintVisible, isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the land map picks a castle and marches there', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(const Progress(grade: 5, storySeen: true));
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Diyar haritası'));
    await tapOn(tester, find.text('Işıkgöl'));
    expect(find.textContaining('sis henüz çok yoğun'), findsOneWidget);
    await tapOn(tester, find.text('Duygu Bahçesi'));
    await tapOn(tester, find.text('Yürüyelim!'));
    final screen = tester.widget<BattleScreen>(find.byType(BattleScreen));
    expect(screen.battle.castle.map, 'feelings');
    await tapOn(tester, find.byTooltip('Kampa dön'));
    expect(find.text('Duygu Bahçesi'), findsOneWidget);
  });

  testWidgets('barracks are built with gold and send units to battle', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      const Progress(grade: 5, gold: 160, storySeen: true),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Şehir'));
    await tapOn(tester, find.text('150 altına kur'));
    expect(store.value.gold, 10);
    expect(store.value.buildings, {Building.barracks});
    await tapOn(tester, find.byTooltip('Kampa dön'));
    await tapOn(tester, find.text('Haritayı aç'));
    await choose(tester, 'Kolay');
    await tapOn(tester, find.text('Kalkancı'));
    final battle = tester
        .widget<BattleScreen>(find.byType(BattleScreen))
        .battle;
    expect(battle.shields, 4);
    expect(find.text('Kalkancı'), findsNothing);
  });

  testWidgets('a foggy page is cleared in the library', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      Progress(
        grade: 5,
        gold: 5,
        storySeen: true,
        buildings: const {Building.library},
        pages: [
          FoggyPage(
            castleId: fractionCastle.id,
            topic: fractionCastle.templates.first.topic,
            due: 10,
            lostGold: 2,
            lastRight: 8,
          ),
        ],
      ),
    )..today = () => 9;
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Şehir'));
    expect(find.text('Yarın yeniden'), findsOneWidget);

    store.today = () => 10;
    await tapOn(tester, find.byTooltip('Kampa dön'));
    await tapOn(tester, find.text('Şehir'));
    await tapOn(tester, find.text('Şimdi aydınlat'));
    final duel = tester.widget<DuelView>(find.byType(DuelView));
    await reply(tester, duel.battle);
    expect(store.value.pages, isEmpty);
    expect(store.value.gold, 5 + 2 + 2 + BattleRules.libraryGold);
    expect(find.textContaining('Sayfa aydınlandı'), findsOneWidget);
  });

  testWidgets('camp, town and land fit a small screen with large text', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, text: 1.5);
    final store = ProgressStore(
      Progress(
        grade: 5,
        gold: 500,
        storySeen: true,
        buildings: const {Building.library},
        pages: [
          for (final castle in castles)
            FoggyPage(
              castleId: castle.id,
              topic: castle.templates.first.topic,
              due: 0,
              lostGold: 2,
            ),
        ],
      ),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    for (final place in ['Şehir', 'Diyar haritası']) {
      await tapOn(tester, find.text(place));
      expect(tester.takeException(), isNull);
      await tapOn(tester, find.byTooltip('Kampa dön'));
    }
  });

  for (final grade in Progress.grades) {
    testWidgets('year $grade is playable from the story to the ending', (
      tester,
    ) async {
      stopMotion(tester);
      phone(tester, size: const Size(740, 360));
      final store = ProgressStore();
      final four = castlesOf(grade);
      await tester.pumpWidget(SisDiyariApp(store: store));
      await tapOn(tester, find.text('$grade.'));
      for (var i = 0; i < 5; i++) {
        await tapOn(tester, find.text('Devam'));
      }
      await tapOn(tester, find.text('Yola çık!'));

      for (final (turn, castle) in four.indexed) {
        expect(find.text(castle.name), findsOneWidget);
        await tapOn(tester, find.text('Haritayı aç'));
        final battle = tester
            .widget<BattleScreen>(find.byType(BattleScreen))
            .battle;
        // One slip, then one question missed twice.
        for (final mistakes in [1, 2]) {
          await choose(tester, Difficulty.values[turn % 3].label);
          for (var i = 0; i < mistakes; i++) {
            await reply(tester, battle, right: false);
          }
          mistakes == 1
              ? await reply(tester, battle)
              : await tapOn(tester, find.text('Anladım'));
        }
        var asked = 0;
        while (!battle.atGate) {
          await choose(tester, Difficulty.values[asked++ % 3].label);
          await reply(tester, battle);
        }
        await tapOn(tester, find.text('Kapıdaki bilmeceyi dinle'));
        battle.question!.lock
            ? await unlock(tester, battle)
            : await reply(tester, battle);
        expect(find.text('${castle.name} kurtuldu!'), findsOneWidget);
        expect(battle.stars, 3);
        await tapOn(tester, find.text('Kampa dön'));
      }

      expect(find.textContaining('Dört kalenin kandilleri'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await tapOn(tester, find.text('Devam'));
      }
      await tapOn(tester, find.text('Kampa dön'));
      expect(find.text('$grade. Diyar, Son Kamp'), findsOneWidget);
      expect(store.value.endingsSeen, {grade});
      expect(store.value.pages, hasLength(four.length));
      expect(
        store.value.army,
        BattleRules.startingArmy +
            four.fold(0, (sum, c) => sum + c.villagers + 80),
      );

      // The ending does not play by itself a second time.
      await tapOn(tester, find.text('Yeniden savaş'));
      await tapOn(tester, find.byTooltip('Kampa dön'));
      expect(find.text('$grade. Diyar, Son Kamp'), findsOneWidget);
    });
  }

  testWidgets('every screen has labelled, large and readable controls', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final semantics = tester.ensureSemantics();
    Future<void> check(String screen) async {
      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
        reason: screen,
      );
      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
        reason: screen,
      );
    }

    await tester.pumpWidget(
      SisDiyariApp(
        store: ProgressStore(
          const Progress(
            grade: 5,
            gold: 120,
            storySeen: true,
            buildings: {Building.barracks},
          ),
        ),
      ),
    );
    await check('camp');
    for (final place in ['Şehir', 'Diyar haritası']) {
      await tapOn(tester, find.text(place));
      await check(place);
      await tapOn(tester, find.byTooltip('Kampa dön'));
    }
    await tapOn(tester, find.text('Haritayı aç'));
    await check('map');
    await tapOn(tester, find.text('Muhafızla savaş'));
    await check('fight');
    await tapOn(tester, find.text('Orta'));
    await check('question');
    semantics.dispose();
  });

  testWidgets('pieces can be dragged into slots and swapped', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final question = Question.arrange(
      scene: 's',
      prompt: 'p',
      pairs: const {'1': 'a', '2': 'b', '3': 'c'},
      shuffled: const ['c', 'a', 'b'],
      hint: 'h',
      solution: 's',
    );
    String? answer;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: ArrangeBoard(
            question: question,
            tried: const {},
            solved: false,
            onAnswer: (value) => answer = value,
          ),
        ),
      ),
    );
    Future<void> drag(String piece, String slot) async {
      final to = tester.getCenter(find.text(slot));
      await tester.timedDragFrom(
        tester.getCenter(find.text(piece)),
        to - tester.getCenter(find.text(piece)),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();
    }

    await drag('a', '2');
    await drag('b', '1');
    await drag('c', '3');
    await drag('a', '1');
    await tester.tap(find.text('Tamam'));
    expect(answer, question.answer);
  });

  testWidgets('big and tall windows show the same picture, larger', (
    tester,
  ) async {
    stopMotion(tester);
    for (final size in const [
      Size(1920, 1080),
      Size(1280, 720),
      Size(720, 900),
      Size(2560, 800),
    ]) {
      phone(tester, size: size);
      final store = ProgressStore(const Progress(grade: 5, storySeen: true));
      await tester.pumpWidget(SisDiyariApp(key: ValueKey(size), store: store));
      await tapOn(tester, find.text('Haritayı aç'));
      await choose(tester, 'Orta');
      final battle = tester
          .widget<BattleScreen>(find.byType(BattleScreen))
          .battle;
      await reply(tester, battle);
      expect(battle.guardianLeft, 12, reason: '$size');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a phone held upright is asked to turn, and keeps its place', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(const Progress(grade: 5, storySeen: true));
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Haritayı aç'));
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.textContaining('yan çevirelim'), findsOneWidget);
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.byType(BattleScreen), findsOneWidget);
  });
}
