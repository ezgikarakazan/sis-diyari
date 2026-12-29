import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'commander_picture.dart';
import 'game_widgets.dart';
import 'map_data.dart';
import 'sprites.dart';
import 'theme.dart';

/// The land freed region by region. [position] is the last freed region; in
/// between, the army is on the road and the next region's fog is lifting.
class ConquestMap extends StatefulWidget {
  const ConquestMap({
    required this.map,
    required this.position,
    this.targets = const {},
    this.onTarget,
    this.army = 0,
    this.rightInset = 0,
    super.key,
  });

  final MapData map;
  final double position;

  /// Selectable regions and the label on each.
  final Map<int, String> targets;
  final ValueChanged<int>? onTarget;

  /// How many soldiers walk behind the commander.
  final int army;

  /// How much of the map is covered on the right.
  final double rightInset;

  static const gate = 9;

  @override
  State<ConquestMap> createState() => _ConquestMapState();
}

class _ConquestMapState extends State<ConquestMap>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  static const _topSea = 26.0;

  /// How far a region's fog has lifted, 0–1.
  double _freed(int region) =>
      (widget.position - region + 1).clamp(0, 1).toDouble();

  MapData get _data => widget.map;

  Offset get _army => _onRoad(_data.roads, widget.position);

  static Offset _onRoad(List<List<Offset>> roads, double position) {
    final i = min(position.floor(), roads.length - 1);
    // The last road ends before the gate, so the army does not hide the castle.
    final reach = i == roads.length - 1 ? .5 : 1;
    final along = (position - i) * reach * (roads[i].length - 1);
    final k = min(along.floor(), roads[i].length - 2);
    return Offset.lerp(roads[i][k], roads[i][k + 1], along - k)!;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final view = box.biggest;
      final open = view.width - widget.rightInset;
      final w = max(open * 1.35, view.height * _data.aspect * 1.12);
      final h = w / _data.aspect;
      // Keep both the army and the selectable regions in view.
      final seen = [
        _army,
        for (final r in widget.targets.keys) _data.centers[r],
      ];
      final focus = seen.reduce((a, b) => a + b) / seen.length.toDouble();
      final left = (open * .5 - focus.dx * w).clamp(open - w, 0.0);
      final top = (view.height * .56 - focus.dy * h).clamp(
        view.height - h,
        _topSea,
      );
      final day = widget.position / ConquestMap.gate;
      final sea = Color.lerp(
        const Color(0xFF0B2A3C),
        const Color(0xFF26698A),
        day,
      )!;
      return ColoredBox(
        color: sea,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            AnimatedPositioned(
              duration: widget.targets.isEmpty
                  ? Duration.zero
                  : pace(context, 500),
              curve: Curves.easeInOut,
              left: left.toDouble(),
              top: top.toDouble(),
              width: w,
              height: h,
              child: AnimatedBuilder(
                animation: _clock,
                builder: (_, _) => _map(Size(w, h), day),
              ),
            ),
            // Blend the top and bottom edges of the picture into the sea.
            for (final (edge, toward) in [
              (top.toDouble() - 1, Alignment.bottomCenter),
              (top + h * .965 + 1, Alignment.topCenter),
            ])
              Positioned(
                left: 0,
                right: 0,
                top: edge,
                height: h * .035,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: -toward,
                        end: toward,
                        colors: [sea, sea.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _map(Size s, double day) {
    final turn = _clock.value * 2 * pi;
    final moving = widget.position != widget.position.roundToDouble();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: _image(_data.picture('map'))),
        Positioned.fill(
          child: _image(_data.picture('sea_night'), (1 - day) * .95),
        ),
        for (var i = 1; i <= ConquestMap.gate; i++)
          if (_freed(i) < 1)
            Positioned.fromRect(
              rect: Rect.fromLTWH(
                _data.fogRects[i - 1].left * s.width,
                _data.fogRects[i - 1].top * s.height,
                _data.fogRects[i - 1].width * s.width,
                _data.fogRects[i - 1].height * s.height,
              ),
              child: _image(_data.picture('fog_$i'), 1 - _freed(i)),
            ),
        Positioned.fill(
          child: CustomPaint(
            painter: _BorderPainter(
              borders: _data.borders,
              position: widget.position,
              targets: widget.targets.keys.toSet(),
              pulse: .5 + .5 * sin(turn * 28),
            ),
          ),
        ),
        for (var i = 1; i < ConquestMap.gate; i++) ...[
          if (_freed(i) == 1 && i < widget.position)
            _flag(_data.centers[i], s, turn + i),
          if (_freed(i) < 1)
            _sprite(
              'foggy',
              846 / 816,
              _data.centers[i],
              s,
              .10 * (1 + _freed(i) * .5),
              opacity: 1 - _freed(i),
              lift: sin(turn * 27 + i * 1.9).abs() * .1,
              tilt: sin(turn * 27 + i * 1.9) * .05,
            ),
        ],
        if (_freed(ConquestMap.gate) < 1)
          _sprite(
            'keeper',
            794 / 926,
            _data.centers.last + const Offset(.09, .005),
            s,
            .19,
            opacity: 1 - _freed(ConquestMap.gate),
            lift: .04 + sin(turn * 13) * .04,
          ),
        for (final MapEntry(key: region, value: label)
            in widget.targets.entries)
          _target(region, label, s, turn),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _TroopPainter(
                roads: _data.roads,
                count: min(widget.army, 60),
                position: widget.position,
                moving: moving,
                seconds: _clock.value * 60,
                light: day,
              ),
            ),
          ),
        ),
        _sprite(
          'commander',
          556 / 929,
          _army,
          s,
          .17,
          lift: moving ? sin(widget.position * pi * 5).abs() * .09 : 0,
          tilt: moving ? sin(widget.position * pi * 10) * .05 : 0,
          glow: 1 - day * .8,
        ),
      ],
    );
  }

  Widget _image(String name, [double opacity = 1]) => Image.asset(
    'assets/images/$name.webp',
    fit: BoxFit.fill,
    opacity: AlwaysStoppedAnimation(opacity),
    gaplessPlayback: true,
    excludeFromSemantics: true,
  );

  Widget _sprite(
    String name,
    double aspect,
    Offset foot,
    Size s,
    double height, {
    double opacity = 1,
    double lift = 0,
    double tilt = 0,
    double glow = 0,
  }) {
    final h = height * s.height;
    final w = h * aspect;
    return Positioned(
      left: foot.dx * s.width - w / 2,
      top: foot.dy * s.height - h * .94,
      width: w,
      height: h,
      child: IgnorePointer(
        child: CustomPaint(
          painter: _ShadowPainter(opacity, glow),
          child: Transform.translate(
            offset: Offset(0, -lift * h),
            child: Transform.rotate(
              angle: tilt,
              alignment: Alignment.bottomCenter,
              child: name == 'commander'
                  ? CommanderPicture(opacity: opacity)
                  : _image(name, opacity),
            ),
          ),
        ),
      ),
    );
  }

  Widget _flag(Offset at, Size s, double turn) {
    final h = s.height * .075;
    return Positioned(
      left: at.dx * s.width - h * .1,
      top: at.dy * s.height - h,
      width: h,
      height: h,
      child: CustomPaint(painter: _FlagPainter(sin(turn * 37))),
    );
  }

  Widget _target(int region, String label, Size s, double turn) {
    final at = _data.centers[region];
    final size = label.length > 2 ? 104.0 : 64.0;
    final dy = region == ConquestMap.gate ? 0.0 : .008 * s.height;
    return Positioned(
      left: at.dx * s.width - size / 2,
      top: at.dy * s.height + dy + sin(turn * 28) * 3,
      width: size,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onTarget?.call(region),
          child: Container(
            height: 48,
            alignment: Alignment.topCenter,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 2),
              decoration: BoxDecoration(
                color: Palette.lamp,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x99000000), blurRadius: 8),
                ],
              ),
              child: Text(
                label,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  color: Palette.ink,
                  fontSize: 18,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BorderPainter extends CustomPainter {
  _BorderPainter({
    required this.borders,
    required this.position,
    required this.targets,
    required this.pulse,
  });

  final List<List<Offset>> borders;
  final double position;
  final Set<int> targets;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    for (var i = 0; i < borders.length; i++) {
      final freed = i == 0 ? 1.0 : (position - i + 1).clamp(0.0, 1.0);
      final path = Path()
        ..addPolygon([
          for (final p in borders[i])
            Offset(p.dx * size.width, p.dy * size.height),
        ], true);
      // A region flashes briefly while its fog lifts.
      final flash = freed > 0 && freed < 1 ? sin(freed * pi) : 0.0;
      if (flash > 0) {
        canvas.drawPath(
          path,
          Paint()
            ..blendMode = BlendMode.plus
            ..color = Palette.lamp.withValues(alpha: flash * .55),
        );
      }
      if (targets.contains(i)) {
        canvas
          ..drawPath(
            path,
            Paint()..color = Palette.lamp.withValues(alpha: .10 + pulse * .16),
          )
          ..drawPath(
            path,
            line
              ..strokeWidth = 4
              ..color = Palette.lamp.withValues(alpha: .65 + pulse * .35),
          );
      } else {
        canvas.drawPath(
          path,
          line
            ..strokeWidth = 1.6 + flash * 5
            ..color = Color.lerp(
              const Color(0x8FA9BEC0),
              const Color(0xC8FFE9B0),
              freed,
            )!,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BorderPainter old) =>
      old.position != position ||
      old.pulse != pulse ||
      old.targets.length != targets.length;
}

class _ShadowPainter extends CustomPainter {
  _ShadowPainter(this.opacity, this.glow);

  final double opacity;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * .48, size.height * .95),
        width: size.width * .9,
        height: size.height * .13,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: .38 * opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    if (glow <= 0) return;
    final rect = Rect.fromCircle(
      center: Offset(size.width * .38, size.height * .54),
      radius: size.height * .95,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(
          colors: [
            Palette.lamp.withValues(alpha: .55 * glow),
            Palette.lamp.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_ShadowPainter old) =>
      old.opacity != opacity || old.glow != glow;
}

class _FlagPainter extends CustomPainter {
  _FlagPainter(this.wave);

  final double wave;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.height;
    canvas.drawLine(
      Offset(u * .1, u),
      Offset(u * .1, 0),
      Paint()
        ..color = const Color(0xFF4A3018)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = u * .07,
    );
    final cloth = Path()
      ..moveTo(u * .12, u * .04)
      ..quadraticBezierTo(
        u * .45,
        u * (.02 + .08 * wave),
        u * .85,
        u * (.16 + .03 * wave),
      )
      ..quadraticBezierTo(u * .62, u * .26, u * .82, u * (.42 + .04 * wave))
      ..quadraticBezierTo(u * .45, u * (.36 + .08 * wave), u * .12, u * .48)
      ..close();
    canvas
      ..drawShadow(cloth, Colors.black, 2, true)
      ..drawPath(
        cloth,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFFD166), Color(0xFFE08A1E)],
          ).createShader(Offset.zero & size),
      );
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.wave != wave;
}

/// The little army that follows the commander on the map.
class _TroopPainter extends CustomPainter {
  _TroopPainter({
    required this.roads,
    required this.count,
    required this.position,
    required this.moving,
    required this.seconds,
    required this.light,
  });

  final List<List<Offset>> roads;
  final int count;
  final double position;
  final bool moving;
  final double seconds;
  final double light;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.height * .15;
    final troops = [
      for (var i = 0; i < count; i++)
        () {
          final lag = .10 + (i / 60) * .75;
          final on = _ConquestMapState._onRoad(roads, max(0, position - lag));
          final angle = i * 2.39996;
          final wide = .010 + .030 * sqrt((i % 12) / 12);
          return (
            i,
            Offset(
              (on.dx + cos(angle) * wide) * size.width,
              (on.dy + sin(angle) * wide * 1.1) * size.height,
            ),
          );
        }(),
    ]..sort((a, b) => a.$2.dy.compareTo(b.$2.dy));
    final batch = SpriteBatch(SpriteSheet.soldiers);
    final shadow = Paint()..color = Colors.black.withValues(alpha: .28);
    for (final (i, at) in troops) {
      canvas.drawOval(
        Rect.fromCenter(center: at, width: cell * .28, height: cell * .1),
        shadow,
      );
      batch.soldier(
        soldierType(i),
        moving ? Move.run : Move.idle,
        seconds + scatter(i, 3) * 2,
        at,
        cell,
        tint: nightTint(.2 + light),
      );
    }
    batch.draw(canvas);
  }

  @override
  bool shouldRepaint(_TroopPainter old) => true;
}
