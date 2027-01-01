import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sis_diyari/audio/game_audio.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/content/class_plan.dart';
import 'package:sis_diyari/content/lessons.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/content/word_castle.dart';
import 'package:sis_diyari/data/progress_store.dart';
import 'package:sis_diyari/audio/voice.dart';
import 'package:sis_diyari/ui/name_screen.dart';
import 'package:sis_diyari/content/chests.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/companion.dart';
import 'package:sis_diyari/domain/farm.dart';
import 'package:sis_diyari/domain/medal.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';
import 'package:sis_diyari/domain/ware.dart';
import 'package:sis_diyari/main.dart';
import 'package:sis_diyari/ui/arrange_board.dart';
import 'package:sis_diyari/ui/battle_screen.dart';
import 'package:sis_diyari/ui/game_widgets.dart';
import 'package:sis_diyari/ui/giant_moves.dart';
import 'package:sis_diyari/ui/commander_picture.dart';
import 'package:sis_diyari/ui/duel_view.dart';
import 'package:sis_diyari/ui/school_screen.dart';
import 'package:sis_diyari/ui/theme.dart';
import 'package:sis_diyari/ui/village_screen.dart';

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
class _LoudVoice extends Voice {
  _LoudVoice() {
    available.value = true;
  }

  Role? role;

  @override
  void speak(String text, {bool english = false, Role role = Role.narrator}) {
    this.role = role;
    speaking.value = text;
  }

  @override
  void stop() => speaking.value = null;
}

Future<void> reply(
  WidgetTester tester,
  Battle battle, {
  bool right = true,
}) async {
  final q = battle.question!;
  // The counters at the top may show the same number as an answer.
  Finder option(String text) =>
      find.descendant(of: find.byType(GameButton), matching: find.text(text));
  if (!q.arranged) {
    final choice = right
        ? q.answer
        : q.choices.firstWhere(
            (c) => c != q.answer && !battle.wrongChoices.contains(c),
          );
    await tapOn(tester, option(choice));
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

/// Answers the giant's three riddles.
Future<void> defeat(WidgetTester tester, Battle battle) async {
  await tapOn(tester, find.text('Devin karşısına çık'));
  for (var i = 0; i < BattleRules.giantRiddles; i++) {
    battle.question!.lock
        ? await unlock(tester, battle)
        : await reply(tester, battle);
  }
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
    await defeat(tester, battle);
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
      Progress(
        grade: 5,
        gold: 160,
        storySeen: true,
        castles: {fractionCastle.id: const CastleProgress(securedRegions: 2)},
      ),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Köyüm'));
    await tapOn(tester, find.bySemanticsLabel('Kışla, 150 altın'));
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
    // The new shield shows at once, not only after the next answer.
    expect(find.byIcon(Icons.shield_rounded), findsNWidgets(4));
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
    await tapOn(tester, find.text('Köyüm'));
    await tapOn(tester, find.bySemanticsLabel('Kütüphane'));
    expect(find.text('Yarın yeniden'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Kapat'));

    store.today = () => 10;
    await tapOn(tester, find.byTooltip('Kampa dön'));
    await tapOn(tester, find.text('Köyüm'));
    await tapOn(tester, find.bySemanticsLabel('Kütüphane'));
    await tapOn(tester, find.text('Şimdi aydınlat'));
    final duel = tester.widget<DuelView>(find.byType(DuelView));
    await reply(tester, duel.battle);
    expect(store.value.pages, isEmpty);
    expect(store.value.gold, 5 + 2 + 2 + BattleRules.libraryGold);
    expect(find.textContaining('Sayfa aydınlandı'), findsOneWidget);
  });

  testWidgets('camp, village and land fit a small screen with large text', (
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
    for (final place in ['Köyüm', 'Diyar haritası']) {
      await tapOn(tester, find.text(place));
      expect(tester.takeException(), isNull);
      await tapOn(tester, find.byTooltip('Kampa dön'));
    }
  });

  testWidgets('seeds become a meal, with the finger and with taps', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      Progress(
        grade: 5,
        storySeen: true,
        buildings: const {Building.canteen, Building.mill},
        farm: const Farm(water: 6),
        castles: {fractionCastle.id: const CastleProgress(securedRegions: 1)},
      ),
    );
    var now = 5000;
    store.seconds = () => now;
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Köyüm'));
    await tapOn(tester, find.bySemanticsLabel('Tohum sandığını aç'));
    expect(store.value.farm.seeds, {Crop.wheat: 2, Crop.carrot: 1});

    // One sweep sows two beds, and there is no third seed of that kind.
    Offset bed(int i) =>
        tester.getCenter(find.bySemanticsLabel(RegExp('^$i. tarla')));
    Future<void> sweep(String tool, int beds) async {
      final hand = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel(RegExp('^$tool'))),
      );
      await hand.moveBy(const Offset(0, -30));
      for (var i = 1; i <= beds; i++) {
        await hand.moveTo(bed(i));
        await tester.pump();
      }
      await hand.up();
      await tester.pumpAndSettle();
    }

    await sweep('Buğday tohumu', 3);
    expect(store.value.farm.beds.nonNulls, hasLength(2));
    await tapOn(tester, find.bySemanticsLabel(RegExp('^3. tarla')));
    expect(store.value.farm.beds[2]!.crop, Crop.carrot);

    // Two sweeps with the can make everything ripe.
    await sweep('Su kabı', 3);
    expect(find.text('2:30'), findsOneWidget);
    now += 30;
    await tapOn(tester, find.bySemanticsLabel(RegExp('^1. tarla')));
    expect(store.value.farm.water, 2);
    expect(store.value.farm.canPick(0, now), isTrue);
    // The others ripen on their own.
    now += 120;
    for (var i = 1; i <= 3; i++) {
      await tapOn(tester, find.bySemanticsLabel(RegExp('^$i. tarla')));
    }
    expect(store.value.farm.food, 3 * Farm.foodPerPlant);
    expect(store.value.gold, 3 * Building.mill.perks.first);

    await tapOn(tester, find.bySemanticsLabel('Yemekhane'));
    await tapOn(tester, find.text('İçeri gir'));
    // Two wrong tables, then the explanation: the meal is served all the same.
    final basket = find.textContaining('Kalan: ');
    while (tester.widget<Text>(basket).data != 'Kalan: 0') {
      await tapOn(tester, find.bySemanticsLabel('Mavi masa: 5 ekmek koy'));
    }
    await tapOn(tester, find.text('Sofrayı kur'));
    await tapOn(tester, find.text('Sofrayı kur'));
    await tapOn(tester, find.text('Anladım, sofrayı kur'));
    await tapOn(tester, find.text('Köye dön'));
    expect(
      store.value.army,
      BattleRules.startingArmy + Building.canteen.perks.first,
    );
    expect(store.value.farm.food, 2);
  });

  testWidgets('a closed building leads to its castle on the land map', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      const Progress(grade: 5, gold: 900, storySeen: true),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Köyüm'));
    await tapOn(tester, find.bySemanticsLabel('3. tarla, kilitli'));
    expect(find.textContaining('Kesir Köprüsü çevresinde 1'), findsOneWidget);
    await tapOn(tester, find.bySemanticsLabel('Değirmen, kilitli'));
    expect(find.text('200 altına kur'), findsNothing);
    await tapOn(tester, find.text('Haritada göster'));
    expect(find.textContaining('Değirmen (2 bölge)'), findsOneWidget);

    // And back to the village from there.
    await tapOn(tester, find.bySemanticsLabel('Köyüm'));
    expect(find.bySemanticsLabel('Değirmen, kilitli'), findsOneWidget);
  });

  testWidgets('everybody in the story speaks in a voice of their own', (
    tester,
  ) async {
    final silent = Voice.instance;
    final voice = Voice.instance = _LoudVoice();
    addTearDown(() => Voice.instance = silent);
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    var done = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: NameScreen(army: 50, onDone: () => done = true),
      ),
    );
    await tester.pumpAndSettle();
    final roles = <Role?>[voice.role];
    expect(voice.speaking.value, contains('feneri yandı'));
    Future<void> next(String label) async {
      await tapOn(tester, find.text(label));
      roles.add(voice.role);
    }

    await next('Devam');
    await next('Devam');
    await tapOn(tester, find.text('Taşa bak'));
    expect(voice.speaking.value, isNull);
    await tapOn(tester, find.textContaining('ikinci harf'));
    expect(voice.speaking.value, contains('ikinci harf'));
    await tapOn(tester, find.widgetWithText(GameButton, 'M'));
    expect(voice.speaking.value, isNull);
    await next('Adını ona söyle');
    expect(voice.speaking.value, contains('Benim adım Umut'));
    GameAudio.instance.toggleMute();
    expect(voice.speaking.value, isNull);
    GameAudio.instance.toggleMute();
    expect(voice.speaking.value, isNotNull);
    await next('Devam');
    await next('Devam');
    await next('Devam');
    expect(roles, [
      Role.narrator,
      Role.keeper,
      Role.crow,
      Role.umut,
      Role.umut,
      Role.crow,
      Role.narrator,
    ]);
    await tapOn(tester, find.text('Kampa dön'));
    expect(done, isTrue);
  });

  testWidgets('a question is read aloud and its word is kept', (tester) async {
    final silent = Voice.instance;
    final voice = Voice.instance = _LoudVoice();
    addTearDown(() => Voice.instance = silent);
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      const Progress(
        grade: 6,
        storySeen: true,
        buildings: {Building.library},
        pages: [
          FoggyPage(
            castleId: 'turkish6-saying-square',
            topic: 'Deyimler ve atasözleri',
            due: 0,
            lostGold: 0,
          ),
        ],
      ),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Köyüm'));
    await tapOn(tester, find.bySemanticsLabel('Kütüphane'));
    await tapOn(tester, find.text('Deyimler ve atasözleri'));
    final battle = tester.widget<DuelView>(find.byType(DuelView)).battle;
    await tapOn(tester, find.byTooltip('Sesli oku'));
    expect(voice.speaking.value, contains(battle.question!.prompt));
    expect(voice.speaking.value, contains(battle.question!.answer));
    await reply(tester, battle);
    expect(voice.speaking.value, isNull);
    expect(store.value.words, {battle.question!.word});

    await tapOn(tester, find.bySemanticsLabel('Kütüphane'));
    await tapOn(tester, find.textContaining('Söz defteri: 1 /'));
    expect(find.text(battle.question!.word!), findsOneWidget);
    await tapOn(tester, find.byTooltip('Sesli oku'));
    expect(voice.speaking.value, startsWith(battle.question!.word!));
    await tapOn(tester, find.byTooltip('Köye dön'));
  });

  testWidgets('hidden chests open with a riddle, or wait for a day', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      Progress(
        grade: 7,
        storySeen: true,
        castles: {
          castlesOf(7).first.id: const CastleProgress(securedRegions: 6),
        },
      ),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Diyar haritası'));
    final chest = find.bySemanticsLabel(RegExp('Gizli sandık'));
    expect(chest, findsNWidgets(2));

    await tapOn(tester, chest.first);
    var battle = tester.widget<DuelView>(find.byType(DuelView)).battle;
    await reply(tester, battle);
    expect(store.value.gold, Progress.chestGold);
    expect(store.value.chests, hasLength(1));
    expect(chest, findsOneWidget);

    await tapOn(tester, chest);
    battle = tester.widget<DuelView>(find.byType(DuelView)).battle;
    await reply(tester, battle, right: false);
    await reply(tester, battle, right: false);
    await tapOn(tester, find.text('Anladım'));
    expect(find.textContaining('Yarın yeniden'), findsOneWidget);
    expect(chest, findsNothing);
    expect(store.value.pages, isEmpty);
    expect(openChests(store.value, store.today() + 1), hasLength(1));
  });

  testWidgets('the giant throws fog balls and stamps', (tester) async {
    phone(tester, size: const Size(844, 390));
    final battle = Battle(
      castle: castlesOf(5)[1],
      gold: 0,
      siege: const Siege(regions: BattleRules.pathLength),
      random: Random(3),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: BattleScreen(battle: battle),
      ),
    );
    Future<void> until(Finder finder) async {
      for (var i = 0; i < 400 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(finder, findsOneWidget);
    }

    await until(find.text('Devin karşısına çık'));
    await tester.tap(find.text('Devin karşısına çık'));
    for (final move in [...GiantMove.values, null]) {
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.tap(
        find.descendant(
          of: find.byType(GameButton),
          matching: find.text(battle.question!.answer),
        ),
      );
      await until(find.bySemanticsLabel('Orduyu ileri sür'));
      await tester.dragFrom(const Offset(420, 200), const Offset(300, 0));
      if (move == null) break;
      await until(find.text(move.advice));
      // Even without a finger on the screen the move ends.
      await tester.pump(const Duration(seconds: 1));
      if (move == GiantMove.stomps) {
        for (var i = 0; i < 90; i++) {
          await tester.flingFrom(
            const Offset(300, 250),
            const Offset(0, -60),
            800,
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      for (
        var i = 0;
        i < 400 && find.text(move.advice).evaluate().isNotEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
    await until(find.textContaining('kurtuldu!'));
    await tester.pump(const Duration(seconds: 1));
    expect(battle.phase, BattlePhase.won);
    await tester.pumpWidget(const SizedBox());
  });

  for (final grade in Progress.grades) {
    testWidgets('year $grade: a lesson at school', (tester) async {
      stopMotion(tester);
      phone(tester, size: const Size(667, 375));
      final store = ProgressStore(
        Progress(grade: grade, buildings: const {Building.school}),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: SchoolScreen(store: store, random: Random(grade)),
        ),
      );
      await tapOn(tester, find.byType(GameButton).first);
      for (var i = 0; i < 3; i++) {
        // Try every choice until the child understands.
        for (var step = 0; step < 12; step++) {
          if (find.textContaining('anladım!').evaluate().isNotEmpty) break;
          final open = find.byWidgetPredicate(
            (w) => w is GameButton && w.onTap != null,
          );
          await tapOn(tester, open.first);
        }
        await tapOn(tester, find.text(i < 2 ? 'Sıradaki soru' : 'Dersi bitir'));
      }
      expect(find.text('Ders bitti!'), findsOneWidget);
      expect(store.value.gold, inInclusiveRange(8, 14));
      expect(store.value.countOf(Count.lessons), 1);
      // Teaching is not a test: nothing goes into the report.
      expect(store.value.topics, isEmpty);
    });
  }

  testWidgets('two players pull a rope in turn', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(const Progress(grade: 5, storySeen: true));
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Görevler'));
    await tapOn(tester, find.text('İki kişilik yarış'));
    await tapOn(tester, find.bySemanticsLabel('Turuncu takım, 8. sınıf'));
    await tapOn(tester, find.text('Başla!'));
    for (var i = 0; i < 10; i++) {
      final blue = i.isEven;
      expect(
        find.text('Sıra ${blue ? 'Mavi' : 'Turuncu'} takımda!'),
        findsOneWidget,
      );
      await tapOn(tester, find.text('Hazırız!'));
      final battle = tester.widget<DuelView>(find.byType(DuelView)).battle;
      expect(battle.castle.grade, blue ? 5 : 8);
      // Orange is right at the second try only.
      if (!blue) await reply(tester, battle, right: false);
      await reply(tester, battle);
    }
    expect(find.text('Mavi takım kazandı!'), findsOneWidget);
    expect(store.value.gold, 0);
    await tapOn(tester, find.text('Görevlere dön'));
    await tapOn(tester, find.byTooltip('Kampa dön'));
    expect(find.text('Haritayı aç'), findsOneWidget);
  });

  testWidgets('bread is baked with the right amount of flour', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(667, 375));
    final store = ProgressStore(
      const Progress(
        grade: 5,
        gold: 200,
        storySeen: true,
        buildings: {Building.bakery},
        farm: Farm(crates: 0, goods: {Good.wheat: 4}),
      ),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Köyüm'));

    // A better oven first.
    await tapOn(tester, find.bySemanticsLabel('Fırın'));
    await tapOn(tester, find.text('Yükselt: 180 altın'));
    expect(store.value.level(Building.bakery), 2);
    expect(store.value.gold, 20);

    await tapOn(tester, find.bySemanticsLabel('Fırın'));
    await tapOn(tester, find.text('Ekmek yap'));
    // A full jar is never what a recipe asks for in year 5.
    for (var tray = 0; tray < 2; tray++) {
      await tapOn(tester, find.bySemanticsLabel('1/8 bardak un ekle'));
      await tapOn(tester, find.byTooltip('Son bardağı geri al'));
      for (var i = 0; i < 4; i++) {
        await tapOn(tester, find.bySemanticsLabel('1 bardak un ekle'));
      }
      await tapOn(tester, find.text('Pişir'));
      expect(find.textContaining('Bir hakkın daha var'), findsOneWidget);
      await tapOn(tester, find.text('Pişir'));
      expect(find.textContaining('Birlikte bakalım'), findsOneWidget);
      await tapOn(tester, find.text('Anladım, pişir'));
      expect(store.value.farm.goodsOf(Good.bread), 3 * (tray + 1));
      if (tray == 0) await tapOn(tester, find.text('Yeni tepsi'));
    }
    await tapOn(tester, find.text('Köye dön'));
    expect(find.bySemanticsLabel('Fırın'), findsOneWidget);
  });

  testWidgets('animals are bought, fed and sold at the market', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      const Progress(
        grade: 5,
        gold: 200,
        storySeen: true,
        buildings: {Building.market},
        farm: Farm(crates: 0, goods: {Good.wheat: 1}),
      ),
    );
    var now = 9000;
    store.seconds = () => now;
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Köyüm'));
    await tapOn(tester, find.text('Çiftlik'));

    await tapOn(tester, find.bySemanticsLabel('Tavuk, 40 altın'));
    await tapOn(tester, find.text('40 altına al'));
    await tapOn(tester, find.byTooltip('Tavuk al'));
    await tapOn(tester, find.text('40 altına al'));
    expect(store.value.gold, 120);
    await tapOn(tester, find.bySemanticsLabel('Tavuk, acıktı'));
    expect(store.value.farm.goodsOf(Good.wheat), 0);
    now += Plant.growSeconds;
    await tester.pump(const Duration(seconds: 1));
    await tapOn(tester, find.bySemanticsLabel('Tavuk, Yumurta hazır'));
    expect(store.value.farm.goodsOf(Good.egg), 2);

    // Give the change in coins: first too little, then right.
    await tapOn(tester, find.bySemanticsLabel('Pazar yeri'));
    await tapOn(tester, find.bySemanticsLabel('1 altın ekle'));
    final text = tester.widget<Text>(find.textContaining('Müşteri')).data!;
    final eggs = int.parse(RegExp(r'Müşteri (\d+)').firstMatch(text)![1]!);
    final paid = int.parse(
      RegExp(r'alıyor, (\d+) altın').firstMatch(text)![1]!,
    );
    await tapOn(tester, find.text('Ver'));
    expect(find.textContaining('Bir hakkın daha var'), findsOneWidget);
    await tapOn(tester, find.bySemanticsLabel('1 altını geri al'));
    var left = paid - eggs * Good.egg.price;
    for (final coin in [50, 20, 10, 5, 1]) {
      for (; left >= coin; left -= coin) {
        await tapOn(tester, find.bySemanticsLabel('$coin altın ekle'));
      }
    }
    await tapOn(tester, find.text('Ver'));
    expect(find.textContaining('Satış tamam'), findsOneWidget);
    expect(store.value.gold, 120 + eggs * Good.egg.price);
    expect(store.value.farm.goodsOf(Good.egg), 2 - eggs);
  });

  testWidgets('a companion joins, and a new rank is celebrated', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      Progress(
        grade: 5,
        gold: 150,
        storySeen: true,
        castles: {
          fractionCastle.id: const CastleProgress(
            securedRegions: 1,
            siege: Siege(regions: 1, hits: 14),
          ),
        },
      ),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    expect(find.text('Er, 1 bölge sonra Onbaşı'), findsOneWidget);
    await tapOn(tester, find.text('Köyüm'));
    await tapOn(tester, find.text('Çiftlik'));
    await tapOn(tester, find.bySemanticsLabel('Tilki Kıvılcım, 150 altın'));
    await tapOn(tester, find.text('150 altına al'));
    expect(store.value.companion, Companion.fox);
    await tapOn(tester, find.byTooltip('Köye dön'));
    await tapOn(tester, find.byTooltip('Kampa dön'));

    await tapOn(tester, find.text('Kuşatmaya devam'));
    final battle = tester
        .widget<BattleScreen>(find.byType(BattleScreen))
        .battle;
    await choose(tester, 'Kolay');
    await reply(tester, battle);
    expect(
      store.value.gold,
      Difficulty.easy.gold + BattleRules.regionGold + Companion.foxGold,
    );
    await tapOn(tester, find.byTooltip('Kampa dön'));
    expect(find.text('Rütben yükseldi!'), findsOneWidget);
    await tapOn(tester, find.text('Emret Komutanım!'));
    expect(find.text('Onbaşı, 3 bölge sonra Çavuş'), findsOneWidget);
  });

  testWidgets('clothes are tried on, bought and worn', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      const Progress(grade: 5, gold: 100, storySeen: true),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.byTooltip('Komutanı giydir'));
    await tapOn(tester, find.bySemanticsLabel('Pelerin: Mor, 60 altın'));
    expect(store.value.worn, isEmpty);
    await tapOn(tester, find.text('60 altına al'));
    expect(store.value.gold, 40);
    await tapOn(tester, find.bySemanticsLabel('Sancak: Turkuaz, 40 altın'));
    await tapOn(tester, find.text('40 altına al'));
    expect(store.value.worn, {Ware.cloakPurple, Ware.bannerTeal});
    expect(CommanderPicture.worn.value, store.value.worn);
    await tapOn(tester, find.bySemanticsLabel('Pelerin: İlk günkü'));
    expect(store.value.worn, {Ware.bannerTeal});
  });

  testWidgets('new badges are marked until the book was opened', (
    tester,
  ) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      const Progress(
        grade: 5,
        gold: 100,
        storySeen: true,
        counts: {Count.right: 12, Count.picked: 1},
      ),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    expect(store.value.newMedals, {Medal.spark, Medal.harvest});
    await tapOn(tester, find.byTooltip('Rozet defteri'));
    expect(
      find.text('Rozet defteri: 2 / ${Medal.values.length}'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('100 doğru.*12 / 100')), findsOne);
    expect(store.value.newMedals, isEmpty);
  });

  testWidgets('the village is decorated', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      const Progress(grade: 5, gold: 100, storySeen: true),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Köyüm'));
    await tapOn(tester, find.text('Süsle'));
    await tapOn(tester, find.bySemanticsLabel('Çeşme, 100 altın'));
    expect(store.value.wares, {Ware.fountain});
    expect(store.value.gold, 0);
  });

  for (final grade in Progress.grades) {
    testWidgets('year $grade: an exam fills the parents page', (tester) async {
      stopMotion(tester);
      phone(tester, size: const Size(844, 390));
      final store = ProgressStore(
        Progress(grade: grade, gold: 1, storySeen: true),
      );
      await tester.pumpWidget(SisDiyariApp(store: store));
      await tapOn(tester, find.text('Görevler'));
      await tapOn(tester, find.text('Büyük Kuşatma'));
      final topics = <String>{};
      for (var i = 0; i < 20; i++) {
        final battle = tester.widget<DuelView>(find.byType(DuelView)).battle;
        topics.add('${battle.castle.id}|${battle.topic}');
        // The first is right at the second try, the second is missed.
        if (i < 2) await reply(tester, battle, right: false);
        if (i == 1) {
          await reply(tester, battle, right: false);
          await tapOn(tester, find.text('Anladım'));
        } else {
          await reply(tester, battle);
        }
      }
      expect(topics, hasLength(12));
      expect(find.text('20 soruda 18 doğru'), findsOneWidget);
      expect(store.value.gold, 1 + 18 * BattleRules.examGold);
      expect(find.textContaining('Matematik '), findsOneWidget);
      await tapOn(tester, find.text('Görevlere dön'));
      expect(find.textContaining('En iyin: 18/20'), findsOneWidget);
      await tapOn(tester, find.byTooltip('Kampa dön'));

      await tapOn(tester, find.text('Veliler için'));
      final button = await tester.startGesture(
        tester.getCenter(find.text('Basılı tutun')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 3100));
      await button.up();
      await tester.pumpAndSettle();
      expect(find.text('Veli raporu, $grade. sınıf'), findsOneWidget);
      expect(find.textContaining('20 sorunun 18 tanesi'), findsOneWidget);
      expect(find.textContaining('18/20'), findsOneWidget);
    });
  }

  testWidgets('a village job pays gold, water and a crate', (tester) async {
    stopMotion(tester);
    phone(tester, size: const Size(844, 390));
    final store = ProgressStore(
      const Progress(grade: 7, storySeen: true, farm: Farm(crates: 0)),
    );
    await tester.pumpWidget(SisDiyariApp(store: store));
    await tapOn(tester, find.text('Köyüm'));
    expect(find.bySemanticsLabel('Tohum sandığını aç'), findsNothing);
    await tapOn(tester, find.bySemanticsLabel('Köy işleri'));
    for (var i = 0; i < BattleRules.jobQuestions.length; i++) {
      final battle = tester.widget<DuelView>(find.byType(DuelView)).battle;
      if (i == 1) {
        // Missing a question twice shows the solution and goes on.
        await reply(tester, battle, right: false);
        await reply(tester, battle, right: false);
        await tapOn(tester, find.text('Anladım'));
      } else {
        await reply(tester, battle);
      }
    }
    expect(find.textContaining('3 sorudan 2 doğru\n12 altın'), findsOneWidget);
    expect(store.value.farm.water, 2);
    expect(store.value.gold, 2 + 5 + BattleRules.jobGold);
    expect(store.value.pages, hasLength(1));
    await tapOn(tester, find.text('Köye dön'));
    expect(find.bySemanticsLabel('Tohum sandığını aç'), findsOneWidget);
  });

  testWidgets('the plane brings the crate', (tester) async {
    phone(tester, size: const Size(844, 390));
    final audio = RecordedAudio();
    GameAudio.instance = audio;
    final store = ProgressStore(const Progress(grade: 5, storySeen: true));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: VillageScreen(store: store),
      ),
    );
    final crate = find.bySemanticsLabel('Tohum sandığını aç');
    for (var i = 0; i < 70; i++) {
      expect(i > 65 || crate.evaluate().isEmpty || i > 50, isTrue);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(crate, findsOneWidget);
    expect(audio.sounds, contains(Sfx.plane));
    await tester.tap(crate);
    await tester.pump();
    expect(store.value.farm.crates, 0);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (size, text) in const [
    (Size(844, 390), 1.0),
    (Size(568, 320), 1.0),
    (Size(568, 320), 1.5),
  ]) {
    testWidgets('a teacher makes a test and a child takes it, $size $text', (
      tester,
    ) async {
      stopMotion(tester);
      phone(tester, size: size, text: text);
      final store = ProgressStore(
        const Progress(grade: 6, storySeen: true, gold: 7),
      );
      await tester.pumpWidget(SisDiyariApp(store: store));
      await tapOn(tester, find.text('Görevler'));
      await tapOn(tester, find.text('Sınıf testi'));
      await tapOn(tester, find.textContaining('Öğretmenim'));
      expect(find.text('Kodu kopyala'), findsNothing);
      final topics = allTopicsOf(6);
      for (final i in [0, 13]) {
        await tester.scrollUntilVisible(
          find.text(topics[i].name),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tapOn(tester, find.text(topics[i].name));
      }
      final code = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .firstWhere((t) => ClassPlan.read(t) != null);
      expect(ClassPlan.read(code)!.topics, {0, 13});
      await tapOn(tester, find.byTooltip('Geri dön'));

      Future<void> type(String code) async {
        for (final letter in code.split('')) {
          await tapOn(tester, find.bySemanticsLabel(letter));
        }
      }

      await type('AAAAAAB');
      await tapOn(tester, find.text('Teste başla'));
      expect(find.textContaining('açmadı'), findsOneWidget);
      for (var i = 0; i < 7; i++) {
        await tapOn(tester, find.bySemanticsLabel('Sil'));
      }
      await type(code);
      await tapOn(tester, find.text('Teste başla'));
      final asked = <String>{};
      for (var i = 0; i < 6; i++) {
        final battle = tester.widget<DuelView>(find.byType(DuelView)).battle;
        asked.add(battle.topic!);
        await reply(tester, battle, right: i > 0);
        if (i == 0) await reply(tester, battle);
      }
      expect(asked, {topics[0].name, topics[13].name});
      expect(find.text('6 soruda 5 doğru'), findsOneWidget);
      expect(find.textContaining(code), findsOneWidget);
      expect(store.value.gold, 7);
      expect(store.value.exams, isEmpty);
      await tapOn(tester, find.text('Görevlere dön'));
      await tapOn(tester, find.byTooltip('Kampa dön'));
      expect(find.text('6. Diyar, Son Kamp'), findsOneWidget);
    });
  }

  for (final grade in Progress.grades) {
    testWidgets('year $grade is playable from the story to the ending', (
      tester,
    ) async {
      stopMotion(tester);
      phone(tester, size: const Size(740, 360));
      final store = ProgressStore();
      final four = castlesOf(grade);
      final others = [...subjectCastlesOf(grade).skip(4), harbourOf(grade)];
      await tester.pumpWidget(SisDiyariApp(store: store));
      await tapOn(tester, find.text('$grade.'));
      for (var i = 0; i < 5; i++) {
        await tapOn(tester, find.text('Devam'));
      }
      await tapOn(tester, find.text('Yola çık!'));

      Future<void> free(int turn, Castle castle) async {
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
        await defeat(tester, battle);
        expect(find.text('${castle.name} kurtuldu!'), findsOneWidget);
        expect(battle.stars, 3);
        final rank = store.value.rank;
        await tapOn(tester, find.text('Kampa dön'));
        if (find.text('Emret Komutanım!').evaluate().isNotEmpty) {
          expect(find.text(rank.label), findsWidgets);
          await tapOn(tester, find.text('Emret Komutanım!'));
        }
      }

      for (final (turn, castle) in four.indexed) {
        await free(turn, castle);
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

      // Now the second chapter is open, with the harbour as its last castle.
      for (final (turn, castle) in others.indexed) {
        await free(turn, castle);
      }
      expect(find.textContaining('Uzak Liman’ın feneri'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tapOn(tester, find.text('Devam'));
      }
      await tapOn(tester, find.text('Taşa bak'));
      await tapOn(tester, find.text('K'));
      expect(find.textContaining('içimizde yanan'), findsOneWidget);
      await tapOn(tester, find.widgetWithText(GameButton, 'M'));
      expect(find.bySemanticsLabel('Taşta yazan: UMUT'), findsOneWidget);
      await tapOn(tester, find.text('Adını ona söyle'));
      for (var i = 0; i < 3; i++) {
        await tapOn(tester, find.text('Devam'));
      }
      await tapOn(tester, find.text('Kampa dön'));
      expect(store.value.endingsSeen, {grade, grade + 10});
      expect(Medal.friend.isEarned(store.value), isTrue);
      expect(
        store.value.topics.keys.where((key) => key.contains('harbour')),
        isEmpty,
      );
      expect(
        store.value.pages.where((page) => page.castleId.contains('harbour')),
        isEmpty,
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
    for (final place in ['Köyüm', 'Diyar haritası']) {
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
