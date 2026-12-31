import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/experiments.dart';
import '../data/progress_store.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'read_aloud.dart';
import 'room.dart';
import 'theme.dart';

/// Inside the laboratory. The player moves things with a finger until the
/// experiment does what was asked, and then draws a conclusion.
class LabScreen extends StatefulWidget {
  const LabScreen({required this.store, this.random, super.key});

  final ProgressStore store;
  final Random? random;

  @override
  State<LabScreen> createState() => _LabScreenState();
}

enum _Step { choose, tryOut, conclude, done }

class _LabScreenState extends State<LabScreen> {
  late final _random = widget.random ?? Random();
  Experiment? _experiment;
  var _step = _Step.choose;
  var _value = 0;
  var _missed = false;

  /// What the player concluded, and the choices in a mixed order.
  String? _said;
  List<String> _choices = const [];

  void _begin(ExperimentKind kind) {
    final next = experimentFor(kind, _random);
    GameAudio.instance.play(Sfx.select);
    setState(() {
      _experiment = next;
      _value = next.start;
      _missed = false;
      _said = null;
      _choices = [next.answer, ...next.traps]..shuffle(_random);
      _step = _Step.tryOut;
    });
  }

  void _set(int value) {
    final next = value.clamp(_experiment!.least, _experiment!.most);
    if (_step != _Step.tryOut || next == _value) return;
    GameAudio.instance.play(Sfx.wheel);
    setState(() {
      _value = next;
      _missed = false;
    });
  }

  void _check() {
    final right = _value == _experiment!.target;
    GameAudio.instance.play(right ? Sfx.correct : Sfx.wrong);
    setState(() => right ? _step = _Step.conclude : _missed = true);
  }

  void _conclude(String said) {
    final right = said == _experiment!.answer;
    widget.store.update((now) => now.finishExperiment(right: right));
    GameAudio.instance
      ..play(right ? Sfx.victory : Sfx.wrong)
      ..play(Sfx.coins);
    setState(() {
      _said = said;
      _step = _Step.done;
    });
  }

  String get _advice {
    final experiment = _experiment;
    return switch (_step) {
      _Step.choose => 'Hangi deneyi yapalım Komutanım?',
      _Step.tryOut when _missed => switch (experiment!.kind) {
        ExperimentKind.shadow =>
          'Daha olmadı. Fenere yaklaşınca gölge nasıl değişiyor, izle.',
        ExperimentKind.lever => 'Daha dengede değil. Hangi taraf ağır basıyor?',
        ExperimentKind.float =>
          'Daha olmadı. Kum ekleyince kutu nasıl hareket ediyor?',
      },
      _Step.tryOut => experiment!.goal,
      _Step.conclude => 'Başardın! Şimdi söyle: ${experiment!.question}',
      _Step.done =>
        '${_said == experiment!.answer ? 'İşte bu bir keşif!' : 'Doğrusu: '
                  '${experiment.answer}.'} ${experiment.why}',
    };
  }

  /// Where the moving thing stands for each value, across the picture.
  double _x(double value) => switch (_experiment!.kind) {
    ExperimentKind.shadow => .24 + .48 * value / 6,
    ExperimentKind.lever => .5 + .042 * value,
    ExperimentKind.float => .32 + .06 * value,
  };

  @override
  Widget build(BuildContext context) {
    final experiment = _experiment;
    return Room(
      building: Building.lab,
      advice: _advice,
      align: -.2,
      gold: widget.store.value.gold,
      bottom: _controls(),
      children: (space) => [
        if (experiment != null)
          Positioned.fill(
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (drag) {
                  final part =
                      (drag.localPosition.dx - space.origin.dx) /
                      space.size.width;
                  final near =
                      [
                        for (
                          var v = experiment.least;
                          v <= experiment.most;
                          v++
                        )
                          v,
                      ]..sort(
                        (a, b) => (_x(a.toDouble()) - part).abs().compareTo(
                          (_x(b.toDouble()) - part).abs(),
                        ),
                      );
                  _set(near.first);
                },
                child: TweenAnimationBuilder<double>(
                  key: ObjectKey(experiment),
                  tween: Tween(end: _value.toDouble()),
                  duration: pace(context, 420),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, _) => _scene(experiment, space, value),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _scene(Experiment experiment, RoomSpace space, double value) {
    final h = space.size.height;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _LabPainter(experiment, space, value, _x(value)),
          ),
        ),
        if (experiment.kind == ExperimentKind.shadow) ...[
          _fox(
            space.at(.735, _LabPainter.bench),
            h * .14 * 6 / value,
            shadow: true,
          ),
          _fox(space.at(_x(value), _LabPainter.bench), h * .14),
        ],
      ],
    );
  }

  Widget _fox(Offset foot, double height, {bool shadow = false}) => Positioned(
    left: foot.dx - height,
    top: foot.dy - height,
    width: height * 2,
    height: height,
    child: Image.asset(
      'assets/images/fox.webp',
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      color: shadow ? const Color(0xE61C2430) : null,
      colorBlendMode: BlendMode.srcIn,
      excludeFromSemantics: true,
    ),
  );

  Widget _controls() => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: 680,
      maxHeight: MediaQuery.sizeOf(context).height * .42,
    ),
    child: GamePanel(
      child: SingleChildScrollView(
        child: switch (_step) {
          _Step.choose => Row(
            children: [
              for (final kind in ExperimentKind.values) ...[
                if (kind != ExperimentKind.values.first)
                  const SizedBox(width: 10),
                Expanded(
                  child: GameButton.text(kind.label, onTap: () => _begin(kind)),
                ),
              ],
            ],
          ),
          _Step.tryOut => Row(
            children: [
              _turn(Icons.remove_rounded, 'azalt', -1),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: ReadAloud(
                    '${_experiment!.goal} ${_experiment!.reading(_value)}',
                    child: Text(
                      _experiment!.reading(_value),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16.5,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              _turn(Icons.add_rounded, 'artır', 1),
              const SizedBox(width: 10),
              SizedBox(
                width: 116,
                child: GameButton.text('Tamam', onTap: _check),
              ),
            ],
          ),
          _Step.conclude => Row(
            children: [
              for (final choice in _choices) ...[
                if (choice != _choices.first) const SizedBox(width: 10),
                Expanded(
                  child: GameButton(
                    onTap: () => _conclude(choice),
                    padding: const EdgeInsets.all(9),
                    child: Text(
                      choice,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          _Step.done => Row(
            children: [
              Expanded(
                child: Text(
                  '${widget.store.value.perk(Building.lab) + (_said == _experiment!.answer ? Progress.discoveryGold : 0)} '
                  'altın kazandın.',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Palette.lamp,
                  ),
                ),
              ),
              SizedBox(
                width: 170,
                child: GameButton.text(
                  'Yeni deney',
                  onTap: () => setState(() {
                    _experiment = null;
                    _step = _Step.choose;
                  }),
                ),
              ),
            ],
          ),
        },
      ),
    ),
  );

  Widget _turn(IconData icon, String verb, int by) {
    final next = _value + by;
    final possible = next >= _experiment!.least && next <= _experiment!.most;
    return IconButton(
      tooltip: '${_experiment!.handle}: $verb',
      onPressed: possible ? () => _set(next) : null,
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFF2F7F86),
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0x442F7F86),
        minimumSize: const Size(52, 52),
      ),
      icon: Icon(icon, size: 30),
    );
  }
}

/// The lamp and its light, the lever or the tank, standing on the bench.
class _LabPainter extends CustomPainter {
  _LabPainter(this.experiment, this.space, this.value, this.x);

  final Experiment experiment;
  final RoomSpace space;
  final double value;
  final double x;

  /// Where things stand on the bench, as a part of the picture's height.
  static const bench = .635;

  double get _h => space.size.height;

  @override
  void paint(Canvas canvas, Size size) => switch (experiment.kind) {
    ExperimentKind.shadow => _light(canvas),
    ExperimentKind.lever => _lever(canvas),
    ExperimentKind.float => _tank(canvas),
  };

  void _box(Canvas canvas, Rect rect, Color color, {double round = .012}) {
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(_h * round));
    canvas
      ..drawRRect(
        shape.shift(Offset(0, _h * .008)),
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, _h * .008),
      )
      ..drawRRect(
        shape,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(color, Colors.white, .35)!,
              color,
              Color.lerp(color, Colors.black, .35)!,
            ],
            stops: const [0, .4, 1],
          ).createShader(rect),
      );
  }

  void _write(Canvas canvas, String text, Offset centre, double size) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Baloo2',
          fontSize: _h * size,
          height: 1,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          shadows: const [Shadow(blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, centre - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  void _light(Canvas canvas) {
    final lamp = space.at(.24, bench - .012);
    final ground = space.at(.735, bench);
    // The screen. The outline is as high as the shadow should be.
    final board = Rect.fromLTRB(
      ground.dx - _h * .23,
      ground.dy - _h * .46,
      ground.dx + _h * .23,
      ground.dy,
    );
    _box(canvas, board.inflate(_h * .014), const Color(0xFF8A5A2E));
    canvas.drawRect(board, Paint()..color = const Color(0xFFFFF3CF));
    final goal = ground.dy - _h * .14 * 6 / experiment.target;
    final dash = Paint()
      ..color = const Color(0xFFD8442A)
      ..strokeWidth = max(2, _h * .007);
    for (var i = 0; i < 12; i++) {
      final from = board.left + board.width * i / 12;
      canvas.drawLine(
        Offset(from, goal),
        Offset(from + board.width / 20, goal),
        dash,
      );
    }
    // Light that passes above the fox and reaches the screen.
    final top = ground.dy - _h * .14 * 6 / value;
    canvas.drawPath(
      Path()
        ..moveTo(lamp.dx, lamp.dy)
        ..lineTo(board.left, top)
        ..lineTo(board.left, board.top)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xCCFFD66B), Color(0x33FFE9A8)],
        ).createShader(Rect.fromPoints(lamp, board.topRight)),
    );
    // The lamp.
    final r = _h * .038;
    canvas.drawCircle(
      lamp,
      r * 3,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xCCFFE08A), Color(0x00FFE08A)],
        ).createShader(Rect.fromCircle(center: lamp, radius: r * 3)),
    );
    _box(
      canvas,
      Rect.fromLTWH(lamp.dx - r * 3.2, lamp.dy - r * .8, r * 2.6, r * 1.6),
      const Color(0xFF3B6F8F),
    );
    canvas.drawCircle(lamp, r * .8, Paint()..color = const Color(0xFFFFF4C2));
  }

  void _lever(Canvas canvas) {
    final foot = space.at(.5, bench);
    final step = space.size.width * .042;
    final pivot = foot - Offset(0, _h * .15);
    canvas.drawPath(
      Path()
        ..moveTo(pivot.dx, pivot.dy)
        ..lineTo(foot.dx - _h * .085, foot.dy)
        ..lineTo(foot.dx + _h * .085, foot.dy)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF0B347), Color(0xFFA86216)],
        ).createShader(Rect.fromCircle(center: foot, radius: _h * .1)),
    );
    final turn = experiment.weight * value - (experiment.load * experiment.arm);
    canvas
      ..save()
      ..translate(pivot.dx, pivot.dy)
      ..rotate((turn * .035).clamp(-.24, .24));
    _box(
      canvas,
      Rect.fromLTRB(-step * 6.6, -_h * .024, step * 6.6, 0),
      const Color(0xFFB9793D),
    );
    for (var i = -6; i <= 6; i++) {
      if (i == 0) continue;
      canvas.drawCircle(
        Offset(step * i, -_h * .012),
        _h * .007,
        Paint()..color = const Color(0xFF5B3415),
      );
      _write(canvas, '${i.abs()}', Offset(step * i, _h * .024), .032);
    }
    void put(double at, int kilos, Color color) {
      final w = _h * (.075 + .006 * kilos);
      final tall = _h * (.075 + .011 * kilos);
      final rect = Rect.fromLTWH(at * step - w / 2, -_h * .024 - tall, w, tall);
      canvas.drawArc(
        Rect.fromCenter(
          center: rect.topCenter,
          width: w * .4,
          height: _h * .04,
        ),
        pi,
        pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _h * .011
          ..color = const Color(0xFF3A4046),
      );
      _box(canvas, rect, color, round: .016);
      _write(canvas, '$kilos', rect.center, .056);
    }

    put(-experiment.arm.toDouble(), experiment.load, const Color(0xFFC4472E));
    put(value, experiment.weight, const Color(0xFF2F7F86));
    canvas.restore();
  }

  void _tank(Canvas canvas) {
    final foot = space.at(.5, bench);
    final tank = Rect.fromLTRB(
      foot.dx - _h * .30,
      foot.dy - _h * .40,
      foot.dx + _h * .30,
      foot.dy,
    );
    final surface = tank.top + _h * .13;
    final water = Rect.fromLTRB(tank.left, surface, tank.right, tank.bottom);
    canvas.drawRect(tank, Paint()..color = const Color(0x55E6F7FF));
    final side = _h * .15;
    // It floats with as much under water as it weighs, hangs, or sinks.
    final under = value <= 4
        ? side * value / 4 + max(0, value - 3) * _h * .035
        : side + _h * .035 + (value - 4) * (water.height - side - _h * .035);
    final box = Rect.fromLTWH(
      foot.dx - side / 2,
      surface + under - side,
      side,
      side,
    );
    _box(canvas, box, const Color(0xFFD9C7A0));
    // The sand shows through a window in the box.
    final window = box.deflate(side * .13);
    canvas.drawRect(window, Paint()..color = const Color(0xFF6E7F88));
    canvas.drawRect(
      Rect.fromLTRB(
        window.left,
        window.bottom - window.height * value / 5,
        window.right,
        window.bottom,
      ),
      Paint()..color = const Color(0xFFE3A63B),
    );
    canvas
      ..drawRect(
        water,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x8856C2DE), Color(0xAA1F6F9F)],
          ).createShader(water),
      )
      ..drawLine(
        water.topLeft,
        water.topRight,
        Paint()
          ..color = const Color(0xEEFFFFFF)
          ..strokeWidth = _h * .006,
      );
    // Quarters of the box, to read how much is under water.
    final mark = Paint()
      ..color = const Color(0xCC2B1B0E)
      ..strokeWidth = _h * .004;
    for (var i = 1; i < 4; i++) {
      final y = box.top + side * i / 4;
      canvas
        ..drawLine(Offset(box.left, y), Offset(box.left + side * .11, y), mark)
        ..drawLine(
          Offset(box.right - side * .11, y),
          Offset(box.right, y),
          mark,
        );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(tank, Radius.circular(_h * .012)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _h * .012
        ..color = const Color(0xDDEAF8FF),
    );
  }

  @override
  bool shouldRepaint(_LabPainter old) =>
      old.value != value ||
      old.experiment != experiment ||
      old.space.size != space.size;
}
