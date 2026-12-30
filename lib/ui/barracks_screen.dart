import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/drills.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import '../domain/progress.dart';
import 'room.dart';
import 'sprites.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// Inside the barracks. The units stand in line and say what they can do, and
/// at the straw target the player shoots at the answers of sums done in the
/// head.
class BarracksScreen extends StatefulWidget {
  const BarracksScreen({required this.store, this.random, super.key});

  final ProgressStore store;
  final Random? random;

  static const shots = 8;

  @override
  State<BarracksScreen> createState() => _BarracksScreenState();
}

class _BarracksScreenState extends State<BarracksScreen>
    with TickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );
  late final _arrow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final _random = widget.random ?? Random();
  Unit? _asked;

  /// The sum that is open, or null outside a drill.
  Drill? _drill;
  var _shot = 0;
  var _hits = 0;
  final _missed = <int>{};

  /// The target the arrow flies at.
  int? _aim;
  int? _result;

  Progress get _progress => widget.store.value;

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
    _arrow.dispose();
    super.dispose();
  }

  void _start() {
    GameAudio.instance
      ..play(Sfx.horn)
      ..music(Music.question);
    setState(() {
      _shot = _hits = 0;
      _result = null;
      _asked = null;
      _next();
    });
  }

  void _next() {
    _missed.clear();
    _aim = null;
    _arrow.value = 0;
    final last = _drill?.text;
    do {
      _drill = drillFor(_progress.grade!, _random);
    } while (_drill!.text == last);
  }

  Future<void> _shoot(int target) async {
    if (_aim != null) return;
    GameAudio.instance.play(Sfx.arrow);
    setState(() => _aim = target);
    if (!MediaQuery.disableAnimationsOf(context)) {
      try {
        await _arrow.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    if (_drill!.targets[target] != _drill!.answer) {
      GameAudio.instance.play(Sfx.wrong);
      setState(() {
        _missed.add(target);
        _aim = null;
      });
      return;
    }
    GameAudio.instance.play(Sfx.correct);
    if (_missed.isEmpty) _hits++;
    if (!MediaQuery.disableAnimationsOf(context)) {
      setState(() {});
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
    }
    setState(() {
      _shot++;
      if (_shot < BarracksScreen.shots) return _next();
      _drill = null;
      _aim = null;
      _result = _hits;
      widget.store.update((now) => now.finishDrill(_hits));
      GameAudio.instance
        ..music(Music.camp)
        ..play(Sfx.victory);
    });
  }

  @override
  Widget build(BuildContext context) {
    final drill = _drill;
    return Room(
      building: Building.barracks,
      align: .3,
      gold: _progress.gold,
      advice: drill != null
          ? _missed.isEmpty
                ? null
                : 'Az kaldı! Bir daha hesapla ve nişan al.'
          : _result != null
          ? '${BarracksScreen.shots} atışın $_result tanesi ilk seferde '
                'hedefi buldu. $_result altın kazandın!'
          : _asked != null
          ? _progress.units.contains(_asked)
                ? '${_asked!.label}: ${_asked!.power}. Her bölgede bir kez '
                      'çağırabilirsin.'
                : '${_asked!.label} için Kışla '
                      '${Progress.barracksFor(_asked!)}. seviyeye çıkmalı.'
          : 'Askerlere dokun, neler yaptıklarını anlatsınlar. Hedefte de talim '
                'yapabilirsin!',
      children: drill == null ? _hall : (space) => _range(space, drill),
    );
  }

  /// The units in line, and the target at the side.
  List<Widget> _hall(RoomSpace space) {
    final height = space.size.height * .34;
    return [
      IgnorePointer(
        child: AnimatedBuilder(
          animation: _clock,
          builder: (_, _) => CustomPaint(
            size: space.screen,
            painter: _Line(
              _clock.value * 60,
              feet: [for (final unit in Unit.values) _foot(space, unit)],
              height: height,
              here: [
                for (final unit in Unit.values) _progress.units.contains(unit),
              ],
              cheering: _asked,
            ),
          ),
        ),
      ),
      for (final unit in Unit.values)
        Positioned(
          left: _foot(space, unit).dx - max(48, height * .5) / 2,
          top: _foot(space, unit).dy - height * .95,
          width: max(48, height * .5),
          height: height * 1.12,
          child: Tappable(
            label:
                '${unit.label}${_progress.units.contains(unit) ? '' : ', '
                          'henüz gelmedi'}',
            onTap: () {
              GameAudio.instance.play(Sfx.tap);
              setState(() => _asked = unit);
            },
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SignTag(
                  unit.label,
                  icon: _progress.units.contains(unit)
                      ? null
                      : Icons.lock_rounded,
                ),
              ),
            ),
          ),
        ),
      Positioned.fromRect(
        rect: space.box(.845, .54, .40, .52),
        child: Tappable(
          label: 'Talim yap',
          onTap: _start,
          child: const Align(
            alignment: Alignment(0, .62),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SignTag('Talim yap', bright: true),
            ),
          ),
        ),
      ),
    ];
  }

  Offset _foot(RoomSpace space, Unit unit) =>
      space.at(.17 + unit.index * .135, .86);

  /// Four targets on the wall, and an arrow to them.
  List<Widget> _range(RoomSpace space, Drill drill) {
    final Size(width: w, height: h) = space.screen;
    final size = min(h * .36, w * .20);
    Offset centre(int i) => Offset(w * (.17 + i * .22), h * .50);
    final from = Offset(w / 2, h * 1.02);
    return [
      const ColoredBox(color: Color(0x660B1D23)),
      Positioned(
        left: 70,
        right: 70,
        top: h * .04,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
              decoration: BoxDecoration(
                color: Palette.paper,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF7A5228), width: 3),
              ),
              child: Text(
                drill.text,
                style: const TextStyle(
                  fontSize: 32,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  color: Palette.ink,
                ),
              ),
            ),
          ),
        ),
      ),
      for (final (i, target) in drill.targets.indexed)
        Positioned(
          left: centre(i).dx - size / 2,
          top: centre(i).dy - size / 2,
          width: size,
          height: size,
          child: Tappable(
            label: 'Hedef $target',
            onTap: _missed.contains(i) ? null : () => _shoot(i),
            child: Opacity(
              opacity: _missed.contains(i) ? .35 : 1,
              child: CustomPaint(
                painter: _TargetPainter(),
                child: Center(
                  child: FittedBox(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Palette.paper,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Palette.ink, width: 2),
                      ),
                      child: Text(
                        target,
                        style: const TextStyle(
                          fontSize: 27,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          color: Palette.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      if (_aim case final aim?)
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _arrow,
            builder: (_, _) => CustomPaint(
              size: space.screen,
              painter: _ArrowPainter(
                from: from,
                to: centre(aim) + Offset(0, size * .20),
                t: Curves.easeOut.transform(_arrow.value),
                length: size * .62,
              ),
            ),
          ),
        ),
      Positioned(
        right: 12,
        bottom: 10,
        child: SignTag('Atış ${_shot + 1} / ${BarracksScreen.shots}'),
      ),
    ];
  }
}

/// The five units. Those who are not here yet are only shadows.
class _Line extends CustomPainter {
  _Line(
    this.seconds, {
    required this.feet,
    required this.height,
    required this.here,
    required this.cheering,
  });

  final double seconds;
  final List<Offset> feet;
  final double height;
  final List<bool> here;
  final Unit? cheering;

  @override
  void paint(Canvas canvas, Size size) {
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: .28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final batch = SpriteBatch(SpriteSheet.soldiers);
    for (final (i, foot) in feet.indexed) {
      canvas.drawOval(
        Rect.fromCenter(
          center: foot,
          width: height * .32,
          height: height * .08,
        ),
        shadow,
      );
      batch.soldier(
        i % SpriteBatch.soldierTypes,
        here[i] && cheering?.index == i ? Move.cheer : Move.idle,
        here[i] ? seconds + i * .37 : 0,
        foot,
        height,
        tint: here[i] ? Colors.white : const Color(0xFF26343A),
      );
    }
    batch.draw(canvas);
  }

  @override
  bool shouldRepaint(_Line old) => true;
}

class _TargetPainter extends CustomPainter {
  static const _rings = [
    (1.0, Color(0xFFC99A45)),
    (.92, Color(0xFFE9C46B)),
    (.76, Color(0xFF2B8C96)),
    (.58, Color(0xFFF6EFDA)),
    (.40, Color(0xFFD9472B)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(
      centre + Offset(r * .05, r * .09),
      r,
      Paint()
        ..color = const Color(0x73000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    for (final (part, color) in _rings) {
      canvas.drawCircle(centre, r * part, Paint()..color = color);
    }
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x40FFFFFF), Color(0x00FFFFFF), Color(0x33000000)],
        ).createShader(Rect.fromCircle(center: centre, radius: r)),
    );
  }

  @override
  bool shouldRepaint(_TargetPainter old) => false;
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter({
    required this.from,
    required this.to,
    required this.t,
    required this.length,
  });

  final Offset from;
  final Offset to;
  final double t;
  final double length;

  @override
  void paint(Canvas canvas, Size size) {
    final way = to - from;
    final along = way / way.distance;
    final tip = Offset.lerp(from, to, t)!;
    // It gets smaller on its way to the wall.
    final long = length * (1.5 - .8 * t);
    final end = tip - along * long;
    final side = Offset(-along.dy, along.dx) * long * .075;
    canvas
      ..drawLine(
        tip,
        end,
        Paint()
          ..strokeWidth = long * .045
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF7A4B22),
      )
      ..drawPath(
        Path()
          ..moveTo(
            tip.dx + along.dx * long * .06,
            tip.dy + along.dy * long * .06,
          )
          ..lineTo(
            tip.dx - along.dx * long * .14 + side.dx,
            tip.dy - along.dy * long * .14 + side.dy,
          )
          ..lineTo(
            tip.dx - along.dx * long * .14 - side.dx,
            tip.dy - along.dy * long * .14 - side.dy,
          )
          ..close(),
        Paint()..color = const Color(0xFFDDE4E6),
      );
    for (final s in [side, -side]) {
      final a = end + along * long * .22;
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(end.dx + s.dx * 1.3, end.dy + s.dy * 1.3)
          ..lineTo(end.dx, end.dy)
          ..close(),
        Paint()..color = Palette.brick,
      );
    }
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.t != t || old.to != to;
}
