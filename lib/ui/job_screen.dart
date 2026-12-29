import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/castles.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import 'duel_view.dart';
import 'game_widgets.dart';
import 'sprites.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// Three questions from the villagers, for gold. Pops with true when the job was
/// finished, because the plane is then on its way with seeds.
class JobScreen extends StatefulWidget {
  const JobScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<JobScreen> createState() => _JobScreenState();
}

class _JobScreenState extends State<JobScreen>
    with SingleTickerProviderStateMixin {
  static const _questions = BattleRules.jobQuestions;

  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );
  final _random = Random();
  late final int _startGold;
  late Battle _battle;
  var _turn = 0;
  var _right = 0;
  var _pleased = false;
  var _done = false;

  Battle _ask(int turn) {
    final castles = castlesOf(widget.store.value.grade!);
    return widget.store.value.startJob(castles[_random.nextInt(castles.length)])
      ..choose(_questions[turn]);
  }

  @override
  void initState() {
    super.initState();
    _startGold = widget.store.value.gold;
    _battle = _ask(0);
    GameAudio.instance.music(Music.question);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _answered(AnswerResult result) {
    widget.store.update((now) {
      final next = now.afterAnswer(
        _battle,
        result,
        widget.store.today(),
        practice: true,
      );
      // A job is there to earn gold, so mistakes cost nothing here.
      return result == AnswerResult.correct
          ? next
          : next.copyWith(gold: now.gold);
    });
    if (result != AnswerResult.correct) return;
    GameAudio.instance.play(Sfx.coins);
    setState(() {
      _right++;
      _pleased = true;
    });
  }

  void _next() => setState(() {
    _pleased = false;
    if (_turn + 1 < _questions.length) {
      _battle = _ask(++_turn);
      return;
    }
    _done = true;
    _pleased = true;
    widget.store.update((now) => now.finishJob());
    GameAudio.instance
      ..music(Music.camp)
      ..play(Sfx.victory);
  });

  @override
  Widget build(BuildContext context) {
    final scene = AnimatedBuilder(
      animation: _clock,
      builder: (_, _) => Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/village.webp',
            fit: BoxFit.cover,
            alignment: const Alignment(0, .5),
            excludeFromSemantics: true,
          ),
          CustomPaint(painter: _Askers(_clock.value * 60, _turn, _pleased)),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: Palette.deep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_done)
            scene
          else
            DuelView(
              key: ValueKey(_turn),
              battle: _battle,
              practice: true,
              scene: scene,
              onAnswered: _answered,
              onWon: _next,
              onContinue: _next,
            ),
          if (_done) _result() else _hud(),
        ],
      ),
    );
  }

  Widget _hud() => SafeArea(
    minimum: const EdgeInsets.fromLTRB(12, 8, 12, 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackToVillage(onTap: () => Navigator.of(context).pop(false)),
        const SizedBox(width: 8),
        const SoundButton(),
        const Spacer(),
        CountChip(
          Icons.quiz_rounded,
          _turn + 1,
          '. soru, toplam ${_questions.length}',
        ),
        const SizedBox(width: 8),
        CountChip(Icons.paid_rounded, widget.store.value.gold, 'altın'),
      ],
    ),
  );

  Widget _result() => SafeArea(
    minimum: const EdgeInsets.all(12),
    child: Center(
      child: SizedBox(
        width: 460,
        child: GamePanel(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'İş tamam!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: Palette.lamp,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_questions.length} sorudan $_right doğru\n'
                  '${max(0, widget.store.value.gold - _startGold)} altın '
                  've $_right damla su kazandın',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const CrowSays(
                  'Köylüler çok sevindi! Uçak da tohum sandığıyla yola çıktı.',
                ),
                const SizedBox(height: 10),
                GameButton.text(
                  'Köye dön',
                  onTap: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The round button that leads back to the village.
class BackToVillage extends StatelessWidget {
  const BackToVillage({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Köye dön',
    onPressed: onTap,
    style: IconButton.styleFrom(
      backgroundColor: const Color(0xD90D242B),
      foregroundColor: Palette.paper,
      minimumSize: const Size(48, 48),
    ),
    icon: const Icon(Icons.arrow_back_rounded),
  );
}

/// The villager who is asking, with two others behind.
class _Askers extends CustomPainter {
  _Askers(this.seconds, this.turn, this.pleased);

  final double seconds;
  final int turn;
  final bool pleased;

  @override
  void paint(Canvas canvas, Size size) {
    final batch = SpriteBatch(SpriteSheet.soldiers);
    final h = size.height;
    for (final (i, x, y, scale) in [
      (turn + 1, .15, .66, .36),
      (turn + 2, .85, .67, .36),
      (turn, .27, .73, .56),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * x, h * y),
          width: h * scale * .30,
          height: h * scale * .08,
        ),
        Paint()
          ..color = Colors.black.withValues(alpha: .25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      batch.soldier(
        i % SpriteBatch.soldierTypes,
        pleased ? Move.cheer : Move.idle,
        seconds + i * .4,
        Offset(size.width * x, h * y),
        h * scale,
      );
    }
    batch.draw(canvas);
  }

  @override
  bool shouldRepaint(_Askers old) => true;
}
