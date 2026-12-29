import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import 'game_widgets.dart';
import 'sprites.dart';
import 'theme.dart';

/// How the giant and the army are standing while the giant makes its move.
class GiantStance extends ChangeNotifier {
  /// Pictures of the giant.
  static const calm = 0;
  static const throwing = 1;
  static const stomping = 2;
  static const dizzy = 3;

  int _pose = calm;
  int get pose => _pose;
  set pose(int value) {
    if (value == _pose) return;
    _pose = value;
    notifyListeners();
  }

  double _jump = 0;

  /// How high the army is in the air, 0–1.
  double get jump => _jump;
  set jump(double value) {
    if (value == _jump) return;
    _jump = value;
    notifyListeners();
  }
}

enum GiantMove {
  /// It throws small fog creatures, which are caught with a finger.
  fogBalls('Dev sis topu atıyor! Dokun, hepsini havada patlat!'),

  /// It stamps, and the army has to jump over the wave.
  stomps(
    'Dev yere vuracak! Dalga gelince parmağını yukarı kaydır, zıplayalım!',
  );

  const GiantMove(this.advice);

  final String advice;
}

/// The giant's move between two riddles. Nothing can be lost here: what is
/// missed simply comes again, and after a while the move ends by itself.
class GiantMoveView extends StatefulWidget {
  const GiantMoveView({
    required this.move,
    required this.stance,
    required this.onStomp,
    required this.onDone,
    super.key,
  });

  final GiantMove move;
  final GiantStance stance;
  final VoidCallback onStomp;
  final VoidCallback onDone;

  static const balls = 6;
  static const stomps = 3;

  @override
  State<GiantMoveView> createState() => _GiantMoveViewState();
}

class _Ball {
  _Ball(this.index);

  final int index;

  /// When it was thrown last, and when it was caught.
  double? thrown;
  double? caught;
  Offset at = Offset.zero;
}

class _GiantMoveViewState extends State<GiantMoveView>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  )..addListener(_tick);
  final _balls = [for (var i = 0; i < GiantMoveView.balls; i++) _Ball(i)];
  var _done = false;

  double get _now => (_clock.lastElapsedDuration?.inMicroseconds ?? 0) / 1e6;

  // ---- Throwing ----

  static const _pause = .95;
  static const _flight = 2.5;
  double _nextThrow = .7;

  // ---- Stamping ----

  static const _raise = 1.0;
  static const _travel = 1.25;

  /// When the current stamp began, and how many waves were jumped.
  double _stamp = .3;
  var _landed = false;
  var _jumps = 0;
  var _waves = 0;
  double? _leapt;
  double _up = 0;
  var _cleared = false;

  @override
  void initState() {
    super.initState();
    _clock.repeat();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _finish() {
    if (_done) return;
    _done = true;
    widget.stance
      ..pose = GiantStance.calm
      ..jump = 0;
    widget.onDone();
  }

  void _tick() {
    if (_done) return;
    switch (widget.move) {
      case GiantMove.fogBalls:
        _throw();
      case GiantMove.stomps:
        _stampOn();
    }
    if (!_done) setState(() {});
  }

  void _throw() {
    final now = _now;
    final caught = _balls.where((b) => b.caught != null).toList();
    if (caught.length == _balls.length &&
            caught.every((b) => now - b.caught! > .4) ||
        now > 20) {
      return _finish();
    }
    // A ball that got through is thrown once more.
    final next = _balls
        .where(
          (b) =>
              b.caught == null &&
              (b.thrown == null || now - b.thrown! > _flight + .3),
        )
        .firstOrNull;
    widget.stance.pose = next != null && _nextThrow - now < .5
        ? GiantStance.throwing
        : GiantStance.calm;
    if (next != null && now >= _nextThrow) {
      next.thrown = now;
      _nextThrow = now + _pause;
      GameAudio.instance.play(Sfx.arrow);
    }
  }

  void _stampOn() {
    final now = _now;
    final t = now - _stamp;
    widget.stance.pose = t < _raise && t > 0
        ? GiantStance.stomping
        : GiantStance.calm;
    if (t >= _raise && !_landed) {
      _landed = true;
      _cleared = false;
      GameAudio.instance.play(Sfx.clash);
      widget.onStomp();
    }
    final air = _leapt == null ? 1.0 : (now - _leapt!) / .75;
    widget.stance.jump = air < 1 ? sin(air * pi) : 0;
    // The wave reaches the army after two thirds of its way.
    final wave = (t - _raise) / _travel;
    if (!_cleared && wave > .55 && wave < .85 && air > .1 && air < .9) {
      _cleared = true;
      _jumps++;
      GameAudio.instance.play(Sfx.region);
    }
    if (wave >= 1) {
      _waves++;
      if (_jumps == GiantMoveView.stomps || _waves == 7) return _finish();
      _landed = false;
      _stamp = now;
    }
  }

  void _touch(Offset at) {
    // A finger can still be down when the move is over.
    if (_done || !mounted || widget.move == GiantMove.stomps) return;
    final reach = max(46.0, context.size!.height * .15);
    for (final ball in _balls) {
      if (ball.thrown == null || ball.caught != null) continue;
      final t = _now - ball.thrown!;
      if (t > _flight || (ball.at - at).distance > reach) continue;
      ball.caught = _now;
      GameAudio.instance.play(Sfx.correct);
      return;
    }
  }

  void _leap() {
    if (_done || !mounted) return;
    if (_leapt != null && _now - _leapt! < .75) return;
    _leapt = _now;
    GameAudio.instance.play(Sfx.march);
  }

  @override
  Widget build(BuildContext context) {
    final still = widget.move == GiantMove.stomps ? _jumps : _caught;
    final all = widget.move == GiantMove.stomps
        ? GiantMoveView.stomps
        : GiantMoveView.balls;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        _up = 0;
        _touch(event.localPosition);
      },
      onPointerMove: (event) {
        if (event.kind == PointerDeviceKind.mouse && !event.down) return;
        _touch(event.localPosition);
        _up -= event.delta.dy;
        if (widget.move == GiantMove.stomps && _up > 26) {
          _up = 0;
          _leap();
        }
      },
      onPointerUp: (_) {
        // A tap is enough as well.
        if (widget.move == GiantMove.stomps && _up.abs() < 8) _leap();
      },
      child: LayoutBuilder(
        builder: (_, box) => Stack(
          fit: StackFit.expand,
          children: [
            if (widget.move == GiantMove.stomps)
              CustomPaint(
                painter: _WavePainter(
                  _landed ? (_now - _stamp - _raise) / _travel : 0,
                ),
              )
            else
              for (final ball in _balls) ?_ball(ball, box.biggest),
            if (widget.move == GiantMove.stomps && !_cleared)
              _arrow(box.biggest),
            SafeArea(
              minimum: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Row(
                    children: [
                      Expanded(child: CrowSays(widget.move.advice)),
                      const SizedBox(width: 10),
                      Semantics(
                        button: true,
                        label: 'Devin hamlesini geç',
                        onTap: _finish,
                        child: ExcludeSemantics(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xE00D242B),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Palette.lamp, width: 2),
                            ),
                            child: Text(
                              '$still / $all',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Palette.lamp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int get _caught => _balls.where((b) => b.caught != null).length;

  Widget? _ball(_Ball ball, Size size) {
    if (ball.thrown == null) return null;
    final height = size.height * .24;
    if (ball.caught case final caught?) {
      final t = (_now - caught) / .45;
      if (t >= 1) return null;
      return Positioned(
        left: ball.at.dx - height,
        top: ball.at.dy - height,
        width: height * 2,
        height: height * 2,
        child: IgnorePointer(
          child: Transform.scale(
            scale: .4 + t,
            child: Opacity(
              opacity: 1 - t,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white,
                      Color(0xCCFFC145),
                      Color(0x66B9A7E8),
                      Color(0x00B9A7E8),
                    ],
                    stops: [0, .3, .6, 1],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final t = (_now - ball.thrown!) / _flight;
    if (t >= 1) return null;
    final from = Offset(size.width * .70, size.height * .30);
    final to = Offset(
      size.width * (.12 + scatter(ball.index, 71) * .24),
      size.height * .66,
    );
    // Each flies an arc of its own.
    final rise = size.height * (.10 + scatter(ball.index, 72) * .22);
    ball.at = Offset.lerp(from, to, t)! - Offset(0, sin(t * pi) * rise);
    return Positioned(
      left: ball.at.dx - height / 2,
      top: ball.at.dy - height / 2,
      width: height,
      height: height,
      child: Opacity(
        opacity: t > .9 ? (1 - t) * 10 : 1,
        child: Transform.scale(
          scale: min(1, .35 + t * 4),
          child: Transform.rotate(
            angle: sin(_now * 6 + ball.index) * .3,
            child: Image.asset(
              'assets/images/foggy.webp',
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }

  /// Shows when to jump.
  Widget _arrow(Size size) {
    final wave = _landed ? (_now - _stamp - _raise) / _travel : 0.0;
    if (wave < .25 || wave > .85) return const SizedBox();
    return Positioned(
      left: size.width * .22,
      top: size.height * (.40 - .06 * sin(_now * 9).abs()),
      child: const IgnorePointer(
        child: Column(
          children: [
            Icon(
              Icons.keyboard_double_arrow_up_rounded,
              size: 64,
              color: Palette.lamp,
              shadows: [Shadow(blurRadius: 10, color: Palette.ink)],
            ),
            Text(
              'Zıpla!',
              style: TextStyle(
                fontSize: 26,
                height: 1,
                fontWeight: FontWeight.w800,
                color: Palette.lamp,
                shadows: [Shadow(blurRadius: 8, color: Colors.black)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dust rolling over the ground from the giant's foot to the army.
class _WavePainter extends CustomPainter {
  _WavePainter(this.t);

  /// How far it has come, 0–1.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final Size(width: w, height: h) = size;
    final x = w * (.80 - .86 * t);
    final paint = Paint();
    for (var i = 0; i < 26; i++) {
      final row = scatter(i, 81);
      final at = Offset(
        x + (scatter(i, 82) - .3) * w * .10,
        h * (.66 + row * .26) - scatter(i, 83) * h * .10 * sin(t * pi),
      );
      final light = scatter(i, 84);
      canvas.drawCircle(
        at,
        h * (.020 + light * .034),
        paint
          ..color = Color.lerp(
            const Color(0xFFCDB8F5),
            const Color(0xFFE8D8B4),
            light,
          )!.withValues(alpha: .85 * min(1, (1 - t) * 5)),
      );
    }
    // The crest, bright enough to be seen coming.
    canvas.drawPath(
      Path()
        ..moveTo(x, h * .94)
        ..quadraticBezierTo(x - w * .055, h * .76, x + w * .012, h * .60),
      paint
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = h * .028
        ..color = Colors.white.withValues(alpha: .85),
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.t != t;
}
