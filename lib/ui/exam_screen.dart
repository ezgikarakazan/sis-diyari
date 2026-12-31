import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/class_plan.dart';
import '../content/castles.dart';
import '../content/exam_plan.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import 'duel_view.dart';
import 'game_widgets.dart';
import 'sprites.dart';
import 'theme.dart';
import 'village_widgets.dart';
import 'world.dart';

/// Büyük Kuşatma: a mock exam with every subject mixed. Each answer that is
/// right at the first try knocks a stone out of the wall, and the end shows
/// which topics to work on. With a [plan] it is the test of a class, and as
/// training it goes on for as long as the player likes.
class ExamScreen extends StatefulWidget {
  const ExamScreen({required this.store, this.plan, this.random, super.key})
    : training = false;

  const ExamScreen.training({required this.store, this.random, super.key})
    : training = true,
      plan = null;

  final ProgressStore store;
  final ClassPlan? plan;
  final bool training;
  final Random? random;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen>
    with SingleTickerProviderStateMixin {
  late final _fall = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final _random = widget.random ?? Random();
  late List<Task> _topics = _draw();
  late Battle _battle;
  var _turn = 0;

  /// Rounds of training before this one.
  var _round = 0;
  var _done = false;

  /// Whether each question so far was right at the first try.
  final _results = <bool>[];
  int get _right => _results.where((right) => right).length;

  @override
  void initState() {
    super.initState();
    _battle = _ask();
    GameAudio.instance
      ..music(Music.question)
      ..play(Sfx.horn);
  }

  List<Task> _draw() => widget.training
      ? trainingTasks(widget.store.value, _random)
      : widget.plan?.questions ?? examTasks(widget.store.value, _random);

  /// Another round of training.
  void _again() => setState(() {
    _round++;
    _turn = 0;
    _done = false;
    _results.clear();
    _fall.value = 0;
    _topics = _draw();
    _battle = _ask();
    GameAudio.instance
      ..music(Music.question)
      ..play(Sfx.horn);
  });

  @override
  void dispose() {
    _fall.dispose();
    super.dispose();
  }

  Battle _ask() {
    final (topic, level) = _topics[_turn];
    return widget.store.value.startExamQuestion(
      topic.castle,
      topic.name,
      random: widget.plan?.randomFor(_turn),
    )..choose(level);
  }

  void _answered(AnswerResult result) {
    widget.store.update((now) {
      final next = now.afterAnswer(
        _battle,
        result,
        widget.store.today(),
        practice: true,
      );
      // An exam costs nothing, and pays at the end.
      return next.copyWith(gold: now.gold);
    });
    if (_results.length > _turn) return;
    final right = result == AnswerResult.correct;
    setState(() => _results.add(right));
    if (!right) return;
    GameAudio.instance.play(Sfx.clash);
    if (MediaQuery.disableAnimationsOf(context)) {
      _fall.value = 1;
    } else {
      _fall.forward(from: 0);
    }
  }

  void _next() => setState(() {
    if (_turn + 1 < _topics.length) {
      _turn++;
      _battle = _ask();
      return;
    }
    _done = true;
    if (widget.training) {
      widget.store.update((now) => now.finishTraining(_right));
    } else if (widget.plan == null) {
      widget.store.update(
        (now) => now.finishExam(_right, _topics.length, widget.store.today()),
      );
    }
    GameAudio.instance
      ..music(Music.camp)
      ..play(Sfx.victory);
  });

  @override
  Widget build(BuildContext context) {
    final light = _right / _topics.length;
    final scene = Stack(
      fit: StackFit.expand,
      children: [
        World(light: .1 + light * .8, fog: .6 * (1 - light), camera: .1),
        AnimatedBuilder(
          animation: _fall,
          builder: (_, _) => CustomPaint(
            painter: _WallPainter(
              stones: _topics.length,
              fallen: _right,
              fall: _fall.value,
              light: .1 + light * .8,
            ),
          ),
        ),
      ],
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
              key: ValueKey((_round, _turn)),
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
        IconButton(
          tooltip: 'Görevlere dön',
          onPressed: () => Navigator.of(context).pop(),
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xD90D242B),
            foregroundColor: Palette.paper,
            minimumSize: const Size(48, 48),
          ),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(width: 8),
        const SoundButton(),
        const Spacer(),
        CountChip(
          Icons.quiz_rounded,
          _turn + 1,
          '. soru, toplam ${_topics.length}',
        ),
        const SizedBox(width: 8),
        CountChip(Icons.check_circle_rounded, _right, 'doğru'),
      ],
    ),
  );

  /// Right answers by school subject, as on an exam sheet.
  Widget _subjects() {
    final counts = <String, (int, int)>{};
    for (final (i, (topic, _)) in _topics.indexed) {
      final (right, all) = counts[subjectOf(topic.castle)] ?? (0, 0);
      counts[subjectOf(topic.castle)] = (
        right + (_results[i] ? 1 : 0),
        all + 1,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final MapEntry(key: name, value: (right, all)) in counts.entries)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF2F7F86),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$name $right/$all',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _result() {
    final weak = {
      for (final (i, (topic, _)) in _topics.indexed)
        if (!_results[i]) topic.name,
    };
    final plan = widget.plan;
    return SafeArea(
      minimum: const EdgeInsets.all(12),
      child: Center(
        child: SizedBox(
          width: 560,
          child: GamePanel(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${_topics.length} soruda $_right doğru',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 30,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: Palette.lamp,
                    ),
                  ),
                  Text(
                    widget.training
                        ? '$_right altın kazandın. Devam edelim mi?'
                        : plan == null
                        ? '${_right * BattleRules.examGold} altın kazandın.'
                        : 'Sınıf testi ${plan.code}. Bu ekranı öğretmenine '
                              'gösterebilirsin.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                  ),
                  if (!widget.training) _subjects(),
                  const SizedBox(height: 8),
                  CrowSays(
                    weak.isEmpty
                        ? 'Surda tek taş kalmadı! Bütün konular sende.'
                        : 'Şu konulara birlikte bir daha bakalım: '
                              '${weak.join(', ')}.',
                  ),
                  const SizedBox(height: 10),
                  if (widget.training) ...[
                    GameButton.text('$trainingLength soru daha', onTap: _again),
                    const SizedBox(height: 8),
                  ],
                  GameButton.text(
                    'Görevlere dön',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A wall with one stone for every question.
class _WallPainter extends CustomPainter {
  _WallPainter({
    required this.stones,
    required this.fallen,
    required this.fall,
    required this.light,
  });

  final int stones;
  final int fallen;

  /// The latest stone on its way down, 0–1.
  final double fall;
  final double light;

  static const _rows = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = (stones / _rows).ceil();
    final h = size.height * .125;
    final w = size.width * .56 / columns;
    final left = (size.width - w * columns) / 2;
    final ground = size.height * .72;
    final tint = nightTint(light);
    Color shade(Color color) => Color.fromARGB(
      255,
      (color.r * tint.r * 255).round(),
      (color.g * tint.g * 255).round(),
      (color.b * tint.b * 255).round(),
    );

    void stone(Rect rect, int seed, [double alpha = 1]) {
      final base = shade(
        Color.lerp(
          const Color(0xFF9A9284),
          const Color(0xFFBDB4A2),
          scatter(seed, 71),
        )!,
      ).withValues(alpha: alpha);
      final body = RRect.fromRectAndRadius(
        rect.deflate(size.height * .004),
        Radius.circular(size.height * .018),
      );
      canvas
        ..drawRRect(
          body.shift(Offset(0, size.height * .008)),
          Paint()..color = const Color(0xFF1B2326).withValues(alpha: alpha),
        )
        ..drawRRect(
          body,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(base, Colors.white, .22)!,
                base,
                Color.lerp(base, Colors.black, .30)!,
              ],
              stops: const [0, .35, 1],
            ).createShader(rect),
        );
      // A few chips and cracks.
      for (var i = 0; i < 4; i++) {
        canvas.drawCircle(
          Offset(
            rect.left + rect.width * (.12 + scatter(seed + i, 72) * .76),
            rect.top + rect.height * (.2 + scatter(seed + i, 73) * .6),
          ),
          size.height * (.004 + scatter(seed + i, 74) * .006),
          Paint()..color = Color.lerp(base, Colors.black, .25)!,
        );
      }
    }

    // Stones come loose from the top, in a fixed but uneven order.
    final order = [for (var i = 0; i < stones; i++) i]
      ..sort((a, b) {
        final row = (a ~/ columns).compareTo(b ~/ columns);
        return row != 0 ? row : scatter(a, 75).compareTo(scatter(b, 75));
      });
    canvas.drawOval(
      Rect.fromLTWH(
        left - w * .2,
        ground - h * .12,
        w * columns + w * .4,
        h * .4,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: .35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * .1),
    );
    for (final (turn, i) in order.indexed) {
      final row = i ~/ columns;
      final rect = Rect.fromLTWH(
        left + (i % columns) * w + (row.isOdd ? w * .12 : -w * .04),
        ground - h * (_rows - row),
        w,
        h,
      );
      if (turn < fallen - 1 || turn == fallen - 1 && fall >= 1) continue;
      if (turn == fallen - 1) {
        // It tips forward, drops and fades.
        final drop = Curves.easeIn.transform(fall);
        canvas
          ..save()
          ..translate(
            rect.center.dx + w * .5 * fall,
            rect.center.dy + (ground - rect.center.dy) * drop,
          )
          ..rotate(fall * 1.4);
        stone(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          i,
          1 - max(0, fall - .6) / .4,
        );
        canvas.restore();
      } else {
        stone(rect, i);
      }
    }
  }

  @override
  bool shouldRepaint(_WallPainter old) =>
      old.fallen != fallen || old.fall != fall || old.light != light;
}
