import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/lessons.dart';
import '../domain/battle.dart';
import '../domain/progress.dart';
import '../domain/question.dart';
import 'duel_view.dart';
import 'game_widgets.dart';
import 'sprites.dart';
import 'theme.dart';

/// A tug of war for two on one device. The teams answer in turn, each with
/// questions of its own school year. Nothing is saved, so nobody can lose
/// anything.
class VersusScreen extends StatefulWidget {
  const VersusScreen({required this.grade, this.random, super.key});

  /// The school year both sides start with.
  final int grade;
  final Random? random;

  /// What is asked of each side, round by round.
  static const rounds = [
    Difficulty.easy,
    Difficulty.medium,
    Difficulty.medium,
    Difficulty.hard,
    Difficulty.hard,
  ];

  /// A right answer at the second try still pulls a little.
  static const secondPull = 1;

  @override
  State<VersusScreen> createState() => _VersusScreenState();
}

enum _Team {
  blue('Mavi takım', Color(0xFF3F8FD2)),
  orange('Turuncu takım', Color(0xFFE8873A));

  const _Team(this.label, this.color);

  final String label;
  final Color color;
}

class _VersusScreenState extends State<VersusScreen>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );
  late final _random = widget.random ?? Random();
  late final _grades = {for (final team in _Team.values) team: widget.grade};

  /// How often either side has answered; null until the game begins.
  int? _turn;

  /// The device is being handed over.
  var _waiting = true;
  Battle? _battle;

  /// Below 0 the rope is on the blue side.
  int _rope = 0;
  var _slipped = false;

  static final _turns = VersusScreen.rounds.length * _Team.values.length;

  _Team get _team => _Team.values[_turn! % 2];
  bool get _over => _turn != null && _turn! >= _turns;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_clock.isAnimating) {
      unawaited(_clock.repeat().orCancel.catchError((_) {}));
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _start() {
    GameAudio.instance
      ..music(Music.question)
      ..play(Sfx.horn);
    setState(() {
      _turn = 0;
      _rope = 0;
      _waiting = true;
    });
  }

  void _ask() {
    final topics = topicsOf(_grades[_team]!);
    final topic = topics[_random.nextInt(topics.length)];
    setState(() {
      _waiting = false;
      _slipped = false;
      _battle = Progress(grade: _grades[_team]).startExamQuestion(
        topic.castle,
        topic.name,
      )..choose(VersusScreen.rounds[_turn! ~/ 2]);
    });
  }

  void _answered(AnswerResult result) {
    if (result == AnswerResult.hint) _slipped = true;
    if (result != AnswerResult.correct) return;
    final pull = _slipped
        ? VersusScreen.secondPull
        : VersusScreen.rounds[_turn! ~/ 2].power;
    setState(() => _rope += _team == _Team.blue ? -pull : pull);
  }

  void _next() {
    setState(() {
      _turn = _turn! + 1;
      _waiting = true;
      _battle = null;
    });
    if (!_over) return;
    GameAudio.instance
      ..music(Music.camp)
      ..play(Sfx.victory);
  }

  @override
  Widget build(BuildContext context) {
    final scene = TweenAnimationBuilder<double>(
      tween: Tween(end: _rope.toDouble()),
      duration: pace(context, 900),
      curve: Curves.easeInOutBack,
      builder: (_, rope, _) => AnimatedBuilder(
        animation: _clock,
        builder: (_, _) => Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/pasture.webp',
              fit: BoxFit.cover,
              alignment: const Alignment(0, .5),
              excludeFromSemantics: true,
            ),
            CustomPaint(
              painter: _Tug(
                _clock.value * 60,
                rope: rope,
                pulling: _turn != null && !_over,
                winner: !_over || _rope == 0
                    ? null
                    : _rope < 0
                    ? _Team.blue
                    : _Team.orange,
              ),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: Palette.deep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_battle case final battle? when !_waiting)
            DuelView(
              key: ValueKey(_turn),
              battle: battle,
              practice: true,
              scene: scene,
              onAnswered: _answered,
              onWon: _next,
              onContinue: _next,
            )
          else
            scene,
          SafeArea(
            minimum: const EdgeInsets.all(10),
            child: Align(
              alignment: Alignment.topLeft,
              child: Row(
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
                  if (_turn != null && !_over) _flag(),
                ],
              ),
            ),
          ),
          if (_waiting)
            SafeArea(
              minimum: const EdgeInsets.all(12),
              child: Align(
                alignment: const Alignment(0, -.55),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: GamePanel(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: _turn == null
                            ? _setup()
                            : _over
                            ? _result()
                            : _handOver(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Whose turn it is.
  Widget _flag() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: _team.color,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white, width: 2),
    ),
    child: Text(
      '${_team.label} ${_turn! ~/ 2 + 1}/${VersusScreen.rounds.length}',
      textScaler: TextScaler.noScaling,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: Palette.ink,
      ),
    ),
  );

  static const _title = TextStyle(
    fontSize: 25,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: Palette.lamp,
  );

  List<Widget> _setup() => [
    const Text('İki kişilik halat yarışı', style: _title),
    const Text(
      'Sırayla soru çözün, her doğru cevap halatı kendi tarafınıza çeker. '
      'Herkes kendi sınıfını seçsin!',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 16, height: 1.3),
    ),
    const SizedBox(height: 8),
    for (final team in _Team.values)
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  team.label,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color.lerp(team.color, Colors.white, .35),
                  ),
                ),
              ),
            ),
            for (final grade in Progress.grades) ...[
              const SizedBox(width: 6),
              Semantics(
                button: true,
                selected: _grades[team] == grade,
                label: '${team.label}, $grade. sınıf',
                excludeSemantics: true,
                onTap: () => _pick(team, grade),
                child: GestureDetector(
                  onTap: () => _pick(team, grade),
                  child: Container(
                    width: 52,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _grades[team] == grade
                          ? team.color
                          : const Color(0xFF1C3F48),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _grades[team] == grade
                            ? Colors.white
                            : const Color(0x55FFFFFF),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      '$grade',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _grades[team] == grade
                            ? Palette.ink
                            : Palette.paper,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    const SizedBox(height: 4),
    SizedBox(width: 260, child: GameButton.text('Başla!', onTap: _start)),
  ];

  void _pick(_Team team, int grade) {
    GameAudio.instance.play(Sfx.tap);
    setState(() => _grades[team] = grade);
  }

  List<Widget> _handOver() => [
    Text('Sıra ${_team.label}da!', style: _title),
    const SizedBox(height: 8),
    SizedBox(
      width: 260,
      child: GameButton.text(
        'Hazırız!',
        color: Color.lerp(_team.color, Colors.white, .25)!,
        onTap: _ask,
      ),
    ),
  ];

  List<Widget> _result() => [
    Text(
      _rope == 0
          ? 'Berabere! İki takım da çok güçlü.'
          : '${_rope < 0 ? _Team.blue.label : _Team.orange.label} kazandı!',
      textAlign: TextAlign.center,
      style: _title,
    ),
    const Text(
      'Tebrikler, ikiniz de çok iyi çektiniz!',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 16, height: 1.3),
    ),
    const SizedBox(height: 8),
    Row(
      children: [
        Expanded(
          child: GameButton.text(
            'Görevlere dön',
            color: const Color(0xFFE9D8AE),
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GameButton.text(
            'Yeniden',
            onTap: () => setState(() {
              _turn = null;
              _rope = 0;
            }),
          ),
        ),
      ],
    ),
  ];
}

/// Two teams on a rope, with a pennant that shows who is ahead.
class _Tug extends CustomPainter {
  _Tug(
    this.seconds, {
    required this.rope,
    required this.pulling,
    required this.winner,
  });

  final double seconds;
  final double rope;
  final bool pulling;
  final _Team? winner;

  static const _each = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final ground = h * .70;
    final sway = pulling ? sin(seconds * 5) * w * .004 : 0.0;
    final shift = rope.clamp(-14, 14) * w * .012 + sway;
    final hands = ground - h * .105;
    // The line in the grass to pull the pennant across.
    canvas.drawLine(
      Offset(w / 2, ground - h * .02),
      Offset(w / 2, ground + h * .06),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    final cord = Paint()
      ..strokeWidth = h * .020
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF8A5A2B);
    final from = Offset(w * .10 + shift, hands);
    final to = Offset(w * .90 + shift, hands);
    canvas
      ..drawLine(from, to, cord)
      ..drawLine(
        from,
        to,
        cord
          ..strokeWidth = h * .011
          ..color = const Color(0xFFE2BE84),
      );
    for (final team in _Team.values) {
      final left = team == _Team.blue;
      canvas.save();
      if (!left) {
        // The right side is the left one in a mirror.
        canvas
          ..translate(w, 0)
          ..scale(-1, 1);
      }
      final batch = SpriteBatch(SpriteSheet.soldiers);
      final shadow = Paint()
        ..color = Colors.black.withValues(alpha: .25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      for (var i = 0; i < _each; i++) {
        final foot = Offset(
          w * (.13 + i * .075) + (left ? shift : -shift),
          ground + (i.isEven ? 0 : h * .018),
        );
        canvas.drawOval(
          Rect.fromCenter(center: foot, width: h * .10, height: h * .03),
          shadow,
        );
        final won = winner == team;
        batch.soldier(
          i % SpriteBatch.soldierTypes,
          won ? Move.cheer : Move.idle,
          seconds * (pulling ? 1.6 : 1) + i * .3,
          foot,
          h * .36,
          tint: Color.lerp(team.color, Colors.white, .55)!,
          // Everyone leans away from the middle.
          turn: pulling ? -.16 + sin(seconds * 5 + i) * .03 : 0,
        );
      }
      batch.draw(canvas);
      canvas.restore();
    }
    final x = w / 2 + shift;
    canvas.drawPath(
      Path()
        ..moveTo(x - h * .035, hands)
        ..lineTo(x + h * .035, hands)
        ..lineTo(x, hands + h * .10)
        ..close(),
      Paint()..color = Palette.brick,
    );
  }

  @override
  bool shouldRepaint(_Tug old) => true;
}
