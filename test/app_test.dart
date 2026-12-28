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
    await tester.pumpWidget(SisDiyariApp(store: ProgressStore()));
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('on köylü'), findsOneWidget);
    await tester.tap(find.text('Yola çık!'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Haritayı aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kolay'));
    await tester.pumpAndSettle();
    expect(find.textContaining('?'), findsWidgets);
  });

  testWidgets('story can be skipped', (tester) async {
    stopMotion(tester);
    await tester.pumpWidget(SisDiyariApp(store: ProgressStore()));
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

    Future<void> tapText(String text) async {
      final target = find.text(text);
      await tester.scrollUntilVisible(
        target,
        60,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    // Miss one question twice to see the solution.
    await tapText('Orta');
    for (var i = 0; i < 2; i++) {
      await reply(tester, battle, right: false);
    }
    expect(battle.phase, BattlePhase.solution);
    await tapText('Anladım');

    while (!battle.atGate) {
      await tapText('Zor');
      await reply(tester, battle);
    }
    await tapText('Kapıdaki bilmeceyi dinle');
    final digits = battle.question!.answer.split('').map(int.parse).toList();
    for (final (i, name) in ['Onlar', 'Birler'].indexed) {
      final arrow = find.byKey(ValueKey('$name basamağı artır'));
      for (var n = 0; n < digits[i]; n++) {
        await tester.ensureVisible(arrow);
        await tester.pumpAndSettle();
        await tester.tap(arrow);
        await tester.pumpAndSettle();
      }
    }
    await tapText('Kilidi dene');
    expect(find.text('Kesir Köprüsü kurtuldu!'), findsOneWidget);
    expect(battle.stars, 2);
  });

  testWidgets('charge sounds play in order, once each', (tester) async {
    tester.view
      ..physicalSize = const Size(844, 390)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final audio = RecordedAudio();
    GameAudio.instance = audio;
    final battle = Battle(castle: fractionCastle, gold: 0, random: Random(3));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: BattleScreen(battle: battle),
      ),
    );
    await tester.tap(find.text('Orta'));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text(battle.question!.answer));
    for (var i = 0; i < 130; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(audio.sounds, [
      Sfx.tap,
      Sfx.select,
      Sfx.correct,
      Sfx.horn,
      Sfx.charge,
      Sfx.clash,
      Sfx.victory,
      Sfx.coins,
      Sfx.march,
      Sfx.region,
      Sfx.march,
      Sfx.region,
    ]);
    expect(audio.tracks, [Music.map, Music.question, null, Music.map]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the sound button mutes and unmutes', (tester) async {
    stopMotion(tester);
    await tester.pumpWidget(SisDiyariApp(store: ProgressStore()));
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
      const Progress(gold: 42, army: 60, storySeen: true),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    expect(find.text('Ordu: 60 asker    Altın: 42'), findsOneWidget);
  });

  testWidgets('every answer is saved, even if the battle is left early', (
    tester,
  ) async {
    stopMotion(tester);
    final store = ProgressStore(const Progress(storySeen: true));
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tester.tap(find.text('Haritayı aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zor'));
    await tester.pumpAndSettle();
    final battle = tester
        .widget<BattleScreen>(find.byType(BattleScreen))
        .battle;
    await reply(tester, battle);
    expect((store.value.gold, store.value.army), (30, 40));
    expect(store.value.castle(fractionCastle.id).securedRegions, 3);

    await tester.tap(find.byTooltip('Kampa dön'));
    await tester.pumpAndSettle();
    expect(find.text('Ordu: 40 asker    Altın: 30'), findsOneWidget);
  });

  testWidgets('starting over asks first, then plays the story again', (
    tester,
  ) async {
    stopMotion(tester);
    final store = ProgressStore(const Progress(army: 90, storySeen: true));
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
    final store = ProgressStore(const Progress(storySeen: true));
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tester.tap(find.byTooltip('Sesi kapat'));
    expect(store.value.muted, isTrue);
  });

  testWidgets('freeing a castle leads on to the next one', (tester) async {
    stopMotion(tester);
    final store = ProgressStore(
      Progress(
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

    for (var seed = 0; seed < 48; seed++) {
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
      final level = find.text(Difficulty.values[seed ~/ 4 % 3].label);
      await tester.ensureVisible(level);
      await tester.tap(level);
      await tester.pumpAndSettle();
      await reply(tester, battle, right: false);
      expect(battle.hintVisible, isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the land map picks a castle and marches there', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(const Progress(storySeen: true));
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
    final store = ProgressStore(const Progress(gold: 160, storySeen: true));
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Şehir'));
    await tapOn(tester, find.text('150 altına kur'));
    expect(store.value.gold, 10);
    expect(store.value.buildings, {Building.barracks});
    await tapOn(tester, find.byTooltip('Kampa dön'));
    await tapOn(tester, find.text('Haritayı aç'));
    await tapOn(tester, find.text('Kolay'));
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
    expect(store.value.gold, 5 + 10 + 2 + BattleRules.libraryGold);
    expect(find.textContaining('Sayfa aydınlandı'), findsOneWidget);
  });

  testWidgets('camp, town and land fit a small screen with large text', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, text: 1.5);
    final store = ProgressStore(
      Progress(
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

  testWidgets('the whole game is playable, from the story to the ending', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(740, 360));
    final store = ProgressStore();
    await tester.pumpWidget(SisDiyariApp(store: store));
    for (var i = 0; i < 5; i++) {
      await tapOn(tester, find.text('Devam'));
    }
    await tapOn(tester, find.text('Yola çık!'));

    for (final (turn, castle) in castles.indexed) {
      expect(find.text(castle.name), findsOneWidget);
      await tapOn(tester, find.text('Haritayı aç'));
      final battle = tester
          .widget<BattleScreen>(find.byType(BattleScreen))
          .battle;
      // One slip, then one question missed twice.
      for (final mistakes in [1, 2]) {
        await tapOn(tester, find.text(Difficulty.values[turn % 3].label));
        for (var i = 0; i < mistakes; i++) {
          await reply(tester, battle, right: false);
        }
        mistakes == 1
            ? await reply(tester, battle)
            : await tapOn(tester, find.text('Anladım'));
      }
      while (!battle.atGate) {
        final level = Difficulty.values[battle.steps % 3];
        await tapOn(tester, find.text(level.label));
        await reply(tester, battle);
      }
      await tapOn(tester, find.text('Kapıdaki bilmeceyi dinle'));
      if (battle.question!.lock) {
        for (final (i, name) in ['Onlar', 'Birler'].indexed) {
          for (var n = 0; n < int.parse(battle.question!.answer[i]); n++) {
            await tapOn(tester, find.byKey(ValueKey('$name basamağı artır')));
          }
        }
        await tapOn(tester, find.text('Kilidi dene'));
      } else {
        await reply(tester, battle);
      }
      expect(find.text('${castle.name} kurtuldu!'), findsOneWidget);
      expect(battle.stars, 2);
      await tapOn(tester, find.text('Kampa dön'));
    }

    expect(find.textContaining('Dört kalenin kandilleri'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tapOn(tester, find.text('Devam'));
    }
    await tapOn(tester, find.text('Kampa dön'));
    expect(find.text('5. Diyar, Son Kamp'), findsOneWidget);
    expect(store.value.endingSeen, isTrue);
    expect(store.value.pages, hasLength(castles.length));
    expect(
      store.value.army,
      BattleRules.startingArmy +
          castles.fold(0, (sum, c) => sum + c.villagers + 80),
    );

    // The ending does not play by itself a second time.
    await tapOn(tester, find.text('Yeniden savaş'));
    await tapOn(tester, find.byTooltip('Kampa dön'));
    expect(find.text('5. Diyar, Son Kamp'), findsOneWidget);
  });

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
      final store = ProgressStore(const Progress(storySeen: true));
      await tester.pumpWidget(SisDiyariApp(key: ValueKey(size), store: store));
      await tapOn(tester, find.text('Haritayı aç'));
      await tapOn(tester, find.text('Orta'));
      final battle = tester
          .widget<BattleScreen>(find.byType(BattleScreen))
          .battle;
      await reply(tester, battle);
      expect(battle.steps, 2, reason: '$size');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a phone held upright is asked to turn, and keeps its place', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(const Progress(storySeen: true));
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
