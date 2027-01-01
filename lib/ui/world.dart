import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/companion.dart';
import 'commander_picture.dart';
import 'sprites.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// Places in a picture, as fractions of its width and height.
abstract final class _Camp {
  static const aspect = 871 / 486;
  static const lantern = Offset(.7256, .59);
}

/// Cut-out pictures of the characters in a scene.
enum Actor {
  crow('crow', 711 / 881),
  commander('commander', 556 / 929, lantern: Offset(.377, .537)),
  foggy('foggy', 846 / 816),
  keeper('keeper', 794 / 926),
  umut('umut', 794 / 926, lantern: Offset(.713, .543)),
  giant('giant', 1, frames: 4),
  fox('fox', 423 / 480),
  owl('owl', 283 / 396);

  const Actor(this.file, this.aspect, {this.lantern, this.frames = 1});

  final String file;
  final double aspect;

  /// Poses side by side in the picture.
  final int frames;

  /// Where the lit lantern in the character's hand is.
  final Offset? lantern;

  String get asset => 'assets/images/$file.webp';

  static Actor of(Companion companion) => switch (companion) {
    Companion.fox => fox,
    Companion.owl => owl,
  };
}

/// Where a character stands. [foot] is the foot position in the world.
class Placed {
  const Placed(
    this.actor, {
    required this.foot,
    required this.height,
    this.opacity = 1,
    this.flip = false,
    this.phase = 0,
    this.frame = 0,
  });

  final Actor actor;
  final Offset foot;

  /// As a fraction of the scene height.
  final double height;
  final double opacity;
  final bool flip;

  /// The pose to show, for characters with several.
  final int frame;

  /// Keeps characters from moving in unison.
  final double phase;
}

/// Converts places given in screen terms to world units. The world covers the
/// screen, so it can overflow at the sides or at the top.
class WorldFrame {
  WorldFrame(Size view, {required double camera}) {
    final height = max(view.height, view.width / _Camp.aspect);
    final width = height * _Camp.aspect;
    _shown = Size(view.width / width, view.height / height);
    _corner = Offset((1 - _shown.width) * camera, (1 - _shown.height) * .75);
  }

  late final Size _shown;
  late final Offset _corner;

  /// World size of a height given relative to the screen.
  double get scale => _shown.height;

  Offset at(double x, double y) =>
      Offset(_corner.dx + x * _shown.width, _corner.dy + y * _shown.height);
}

Future<void> precacheWorld(BuildContext context) => Future.wait([
  for (final sheet in SpriteSheet.values) sheet.load(),
  for (final name in ['camp_night', 'camp_dawn', 'camp_day', 'fog'])
    precacheImage(AssetImage('assets/images/$name.webp'), context),
  for (final a in Actor.values) precacheImage(AssetImage(a.asset), context),
]);

/// The camp and valley. [light] is foggy night at 0, dawn at 0.5, day at 1.
class World extends StatefulWidget {
  const World({
    required this.light,
    this.fog = 0,
    this.camera = .5,
    this.lantern = 0,
    this.actors = const [],
    this.crowd,
    super.key,
  });

  final double light;

  /// Density of the drifting fog, 0–1.
  final double fog;

  /// Which part shows when the screen is narrower than the picture, 0 left, 1 right.
  final double camera;

  /// How brightly the big lantern burns, 0–1.
  final double lantern;
  final List<Placed> actors;

  /// A crowd painted behind the characters in screen space. Receives the
  /// seconds within the current minute.
  final CustomPainter Function(double seconds)? crowd;

  @override
  State<World> createState() => _WorldState();
}

class _WorldState extends State<World> with SingleTickerProviderStateMixin {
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

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final view = box.biggest;
      final height = max(view.height, view.width / _Camp.aspect);
      final width = height * _Camp.aspect;
      final left = (view.width - width) * widget.camera;
      final top = (view.height - height) * .75;
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: left,
              top: top,
              width: width,
              height: height,
              child: AnimatedBuilder(
                animation: _clock,
                builder: (_, _) =>
                    _scene(Size(width, height), Offset(left, top) & view),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _scene(Size s, Rect view) {
    // One-minute loop; whole multiples do not jump when it restarts.
    final turn = _clock.value * 2 * pi;
    final light = widget.light;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: _picture('camp_night')),
        if (light > 0)
          Positioned.fill(child: _picture('camp_dawn', min(1, light * 2))),
        if (light > .5)
          Positioned.fill(child: _picture('camp_day', light * 2 - 1)),
        if (widget.lantern > 0)
          _glow(
            Offset(_Camp.lantern.dx * s.width, _Camp.lantern.dy * s.height),
            s.height * .42,
            widget.lantern * (.92 + .08 * sin(turn * 41)),
          ),
        if (widget.fog > 0) _fogLayer(s, .30, .46, 1, widget.fog * .8),
        if (widget.crowd case final crowd?)
          Positioned(
            left: -view.left,
            top: -view.top,
            width: view.width,
            height: view.height,
            child: CustomPaint(painter: crowd(_clock.value * 60)),
          ),
        for (final a in widget.actors) ..._actor(a, s, turn),
        if (widget.fog > 0) _fogLayer(s, .66, .50, 2, widget.fog * .7),
      ],
    );
  }

  Widget _picture(String name, [double opacity = 1]) => Image.asset(
    'assets/images/$name.webp',
    fit: BoxFit.fill,
    opacity: AlwaysStoppedAnimation(opacity),
    gaplessPlayback: true,
    excludeFromSemantics: true,
  );

  /// Slides the seamless fog texture sideways. [speed] must be a whole number.
  Widget _fogLayer(Size s, double top, double h, int speed, double opacity) {
    final tile = s.width;
    final shift = _clock.value * speed % 1 * tile;
    return Positioned(
      left: -shift,
      top: top * s.height,
      width: tile * 2,
      height: h * s.height,
      child: Row(
        children: [
          for (var i = 0; i < 2; i++)
            SizedBox(
              width: tile,
              height: h * s.height,
              child: _picture('fog', opacity.clamp(0, 1)),
            ),
        ],
      ),
    );
  }

  Iterable<Widget> _actor(Placed p, Size s, double turn) sync* {
    if (p.opacity <= 0) return;
    final h = p.height * s.height;
    final w = h * p.actor.aspect;
    final beat = turn + p.phase;
    final (double lift, double tilt, double squash) = switch (p.actor) {
      Actor.crow => (0, sin(beat * 23) * .025, sin(beat * 31) * .008),
      Actor.commander => (0, sin(beat * 13) * .006, sin(beat * 17) * .006),
      Actor.foggy => (
        sin(beat * 29).abs() * .05,
        sin(beat * 29) * .05,
        cos(beat * 58) * .03,
      ),
      Actor.fox => (
        sin(beat * 27).abs() * .03,
        sin(beat * 19) * .03,
        sin(beat * 27) * .015,
      ),
      // The owl hovers.
      Actor.owl => (.55 + sin(beat * 21) * .10, sin(beat * 17) * .06, 0),
      // Its feet are a little above the edge of the picture.
      Actor.giant => (-.08, 0, sin(beat * 13) * .012),
      Actor.keeper ||
      Actor.umut => (.03 + sin(beat * 11) * .02, sin(beat * 7) * .015, 0),
    };
    final left = p.foot.dx * s.width - w / 2;
    final top = p.foot.dy * s.height - h * (1 + lift);
    // At night the characters should look like night too.
    final tint = Color.lerp(
      const Color(0xFFA9BECC),
      Colors.white,
      min(1, widget.light * 1.4),
    )!;

    yield Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.identity()
          ..rotateZ(tilt)
          ..scaleByDouble((p.flip ? -1 : 1) * (1 + squash), 1 - squash, 1, 1),
        child: p.actor == Actor.commander
            ? CommanderPicture(tint: tint, opacity: p.opacity)
            : p.actor.frames > 1
            ? SheetPicture(
                p.actor.file,
                columns: p.actor.frames,
                column: p.frame,
                tint: tint,
                opacity: p.opacity,
              )
            : Image.asset(
                p.actor.asset,
                fit: BoxFit.fill,
                color: tint,
                colorBlendMode: BlendMode.modulate,
                opacity: AlwaysStoppedAnimation(p.opacity),
                gaplessPlayback: true,
                excludeFromSemantics: true,
              ),
      ),
    );
    if (p.actor.lantern case final spot?) {
      yield _glow(
        Offset(left + (p.flip ? 1 - spot.dx : spot.dx) * w, top + spot.dy * h),
        h * .62,
        p.opacity *
            (1 - widget.light * .75) *
            (.8 + .12 * sin(beat * 37) + .08 * sin(beat * 83)),
      );
    }
  }

  Widget _glow(Offset at, double radius, double strength) => Positioned(
    left: at.dx - radius,
    top: at.dy - radius,
    width: radius * 2,
    height: radius * 2,
    child: IgnorePointer(
      child: CustomPaint(painter: _GlowPainter(strength.clamp(0, 1))),
    ),
  );
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.strength);

  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFD27A).withValues(alpha: .75 * strength),
            Palette.lamp.withValues(alpha: .28 * strength),
            const Color(0xFFE07A20).withValues(alpha: .09 * strength),
            const Color(0x00E07A20),
          ],
          stops: const [0, .16, .5, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.strength != strength;
}
