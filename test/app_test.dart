import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sis_diyari/audio/game_audio.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/content/word_castle.dart';
import 'package:sis_diyari/data/progress_store.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';
import 'package:sis_diyari/main.dart';
import 'package:sis_diyari/ui/battle_screen.dart';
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
      final q = battle.question!;
      await tapText(
        q.choices.firstWhere(
          (c) => c != q.answer && !battle.wrongChoices.contains(c),
        ),
      );
    }
    expect(battle.phase, BattlePhase.solution);
    await tapText('Anladım');

    while (!battle.atGate) {
      await tapText('Zor');
      await tapText(battle.question!.answer);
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
    await tester.tap(find.text(battle.question!.answer));
    await tester.pumpAndSettle();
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

  testWidgets('word questions fit a small screen with large text', (
    tester,
  ) async {
    stopMotion(tester);
    tester.view
      ..physicalSize = const Size(568, 320)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (var seed = 0; seed < 12; seed++) {
      final battle = Battle(castle: wordCastle, gold: 0, random: Random(seed));
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(seed),
          theme: buildTheme(),
          home: BattleScreen(battle: battle),
        ),
      );
      final level = find.text(Difficulty.values[seed % 3].label);
      await tester.ensureVisible(level);
      await tester.tap(level);
      await tester.pumpAndSettle();
      final q = battle.question!;
      final wrong = find.text(q.choices.firstWhere((c) => c != q.answer));
      await tester.ensureVisible(wrong);
      await tester.pumpAndSettle();
      await tester.tap(wrong);
      await tester.pumpAndSettle();
      expect(battle.hintVisible, isTrue);
      expect(tester.takeException(), isNull);
    }
  });
}
