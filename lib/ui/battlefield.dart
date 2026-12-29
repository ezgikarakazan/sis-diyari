import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'sprites.dart';
import 'theme.dart';

/// The field where the army faces the fog creatures.
///
/// [charge] is the second of the final charge and [raid] the second of a fight
/// after a single right answer; at 0 both sides wait. Creatures are never
/// struck: they dissolve when the army's light reaches them.
class BattlefieldPainter extends CustomPainter {
  BattlefieldPainter({
    required this.seconds,
    required this.army,
    required this.foggies,
    required this.light,
    this.charge = 0,
    this.raid = 0,
    this.standing = 0,
    this.shove = 0,
    this.jump = 0,
    this.enter = 1,
    this.ground = .60,
  });

  final double seconds;
  final int army;
  final int foggies;
  final double light;
  final double charge;
  final double raid;

  /// How many creatures are left when the raid is over.
  final int standing;

  /// The fog pushing the army back after a wrong answer, 0–1.
  final double shove;

  /// Everyone in the army in the air, 0–1.
  final double jump;

  /// Both sides entering the scene, 0–1.
  final double enter;

  /// Height of the rearmost row.
  final double ground;

  static const chargeSeconds = 6.6;
  static const clash = 1.45;
  static const cheerFrom = 5.0;

  /// A raid: the army runs in and strikes and the guardian throws it back. At
  /// [raidHold] the player wipes the fog away by hand, then the commander lands
  /// the blow and everyone falls back.
  static const raidSeconds = 4.3;
  static const raidMeet = 1.2;
  static const raidShove = 1.4;
  static const raidHold = 2.2;
  static const raidBlow = 2.7;
  static const raidReturn = 3.4;

  /// The guardian throwing the army back, 0–1.
  static double shoveAt(double raid) => raid > raidShove && raid < raidHold
      ? sin((raid - raidShove) / (raidHold - raidShove) * pi)
      : 0;

  static const _rows = 6;
  static const _maxDrawn = 110;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.height * .40;
    final tint = nightTint(light);
    final drawn = min(army, _maxDrawn);
    final soldiers = SpriteBatch(SpriteSheet.soldiers);
    final fog = SpriteBatch(SpriteSheet.foggies);
    final glow = Paint()..blendMode = BlendMode.plus;

    // Back to front, so front rows cover the ones behind.
    for (var row = 0; row < _rows; row++) {
      final y = size.height * (ground + row * .038);
      final scale = unit * (.78 + row * .055);
      final shadows = Paint()
        ..color = Colors.black.withValues(alpha: .26)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      void shadow(double x, double w) => canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: scale * w,
          height: scale * w * .3,
        ),
        shadows,
      );

      final flashes = <(Offset, double)>[];
      for (var i = row; i < foggies; i += _rows) {
        final (x, hop, gone) = _foggyAt(i, size);
        final foot = Offset(x, y - hop * scale);
        final s = scale * (.88 + scatter(i, 5) * .3);
        if (gone >= 1) continue;
        if (gone > 0) {
          fog.puff(gone, foot, s);
          flashes.add((foot - Offset(0, s * .3), gone));
        } else {
          shadow(x, .42);
          fog.foggy(
            seconds + scatter(i, 6),
            foot,
            s,
            tint: tint,
            turn: charge > 0 ? -.10 : 0,
          );
        }
      }
      fog.draw(canvas);

      for (var i = row; i < drawn; i += _rows) {
        final (x, move, hop) = _soldierAt(i, size);
        final lift = hop + jump * (.42 + scatter(i, 14) * .16);
        if (x < -scale || x > size.width + scale) continue;
        shadow(x, .27);
        soldiers.soldier(
          soldierType(i),
          move,
          seconds + scatter(i, 3) * 2,
          Offset(x, y - lift * scale),
          scale * (.93 + scatter(i, 4) * .14),
          tint: tint,
        );
      }
      soldiers.draw(canvas);

      for (final (at, t) in flashes) {
        _flash(canvas, glow, at, t, scale);
      }
    }
    if (raid > 0) _bolts(canvas, size);
    _dust(canvas, size);
  }

  (double, Move, double) _soldierAt(int i, Size size) {
    final w = size.width;
    // The golden ratio spreads soldiers evenly without forming a grid.
    final spread = (i * .6180339) % 1;
    final home =
        w * (-.03 + spread * .33) -
        w * .45 * (1 - enter) -
        w * .05 * shove * (.6 + scatter(i, 8) * .8);
    if (raid > 0) return _raiderAt(i, home, w);
    if (charge <= 0) {
      return (home, enter < 1 ? Move.run : Move.idle, 0);
    }
    final start = .15 + (1 - spread) * .35;
    final meet = w * (.42 + scatter(i, 1) * .38);
    final t = ((charge - start) / (clash - .25)).clamp(0.0, 1.0);
    if (t < 1) {
      final x = home + (meet - home) * Curves.easeInQuad.transform(t);
      return (x, charge < start ? Move.idle : Move.run, 0);
    }
    if (charge < cheerFrom + scatter(i, 2) * .3) {
      final push = sin(charge * 7 + i) * w * .008 + (charge - clash) * w * .012;
      return (meet + push, Move.strike, 0);
    }
    return (
      meet + (cheerFrom - clash) * w * .012,
      Move.cheer,
      sin(charge * 8 + i * 1.3).abs() * .05,
    );
  }

  /// A soldier during a raid.
  (double, Move, double) _raiderAt(int i, double home, double w) {
    final start = .1 + scatter(i, 1) * .35;
    // Not everyone finds room in front of the guardian.
    final meet = w * (.40 + scatter(i, 2) * .30);
    if (raid < start) return (home, Move.idle, 0);
    final t = ((raid - start) / (raidMeet - .3)).clamp(0.0, 1.0);
    if (t < 1) {
      return (home + (meet - home) * Curves.easeIn.transform(t), Move.run, 0);
    }
    final shoved = shoveAt(raid - scatter(i, 3) * .08);
    final leave = raidReturn + scatter(i, 4) * .2;
    if (raid < leave) {
      final push = sin(seconds * 8 + i) * w * .008;
      return (
        meet + push - shoved * w * (.06 + scatter(i, 5) * .05),
        raid > raidBlow + .25 ? Move.cheer : Move.strike,
        shoved * .16,
      );
    }
    final back = ((raid - leave) / .65).clamp(0.0, 1.0);
    return (
      meet + (home - meet) * Curves.easeInOut.transform(back),
      Move.idle,
      sin(back * pi * 3).abs() * .10,
    );
  }

  /// Light the army throws ahead of itself.
  void _bolts(Canvas canvas, Size size) {
    final paint = Paint()
      ..blendMode = BlendMode.plus
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 16; i++) {
      final t = (raid - scatter(i, 41) * .7) / .55;
      if (t <= 0 || t >= 1) continue;
      Offset at(double t) => Offset(
        size.width * (.12 + scatter(i, 42) * .2 + t * .52),
        size.height * (.62 + scatter(i, 43) * .1 - sin(t * pi) * .26),
      );
      for (final (width, alpha) in const [(.022, .30), (.007, .95)]) {
        canvas.drawLine(
          at(max(0, t - .10)),
          at(t),
          paint
            ..strokeWidth = size.height * width
            ..color = Palette.lamp.withValues(alpha: alpha),
        );
      }
    }
  }

  /// Position, hop and dissolve (0–1).
  (double, double, double) _foggyAt(int i, Size size) {
    final w = size.width;
    final spread = (i * .6180339 + .31) % 1;
    final home =
        w * (.70 + spread * .28) +
        w * .4 * (1 - enter) -
        w * .11 * shove * (.6 + scatter(i, 9) * .8);
    final idle = sin(seconds * 3.1 + i * 1.7).abs() * .05;
    if (raid > 0) {
      final near = Curves.easeInOut.transform(
        ((raid - .3) / .9).clamp(0.0, 1.0) -
            ((raid - raidReturn) / .7).clamp(0.0, 1.0),
      );
      final gone = i < standing
          ? 0.0
          : ((raid - raidBlow - scatter(i, 13) * .3) / .55).clamp(0.0, 1.0);
      return (
        home -
            w * near * (.06 + scatter(i, 11) * .10) -
            shoveAt(raid) * w * .03,
        idle + near * sin(seconds * 11 + i).abs() * .10,
        gone,
      );
    }
    if (charge <= 0) return (home, idle + shove * .08, 0);
    final meet = w * (.52 + scatter(i, 11) * .32);
    final t = ((charge - .3 - scatter(i, 12) * .2) / 1.05).clamp(0.0, 1.0);
    final x = home + (meet - home) * Curves.easeInQuad.transform(t);
    final hop = sin(charge * 11 + i).abs() * .13;
    final pop = clash + .15 + 3.0 * ((i + scatter(i, 13)) / foggies);
    return (x, hop, ((charge - pop) / .62).clamp(0.0, 1.0));
  }

  void _flash(Canvas canvas, Paint paint, Offset at, double t, double scale) {
    final fade = pow(1 - t, 1.6).toDouble();
    final radius = scale * (.25 + t * .55);
    paint.shader = RadialGradient(
      colors: [
        Colors.white.withValues(alpha: .75 * fade),
        Palette.lamp.withValues(alpha: .40 * fade),
        Palette.lamp.withValues(alpha: 0),
      ],
      stops: const [0, .3, 1],
    ).createShader(Rect.fromCircle(center: at, radius: radius));
    canvas.drawCircle(at, radius, paint);
    paint.shader = null;
    for (var k = 0; k < 9; k++) {
      final angle = k * 2 * pi / 9 + at.dx;
      final reach = scale * (.15 + t * (.35 + scatter(k, 21) * .35));
      canvas.drawCircle(
        at + Offset(cos(angle), sin(angle) * .8) * reach,
        scale * .022 * (1 - t),
        paint..color = Palette.lamp.withValues(alpha: fade),
      );
    }
    paint.color = Colors.white;
  }

  void _dust(Canvas canvas, Size size) {
    if (charge <= .2 || charge > 2.4) return;
    final paint = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.height * .018);
    for (var i = 0; i < 26; i++) {
      final born = .25 + scatter(i, 31) * 1.2;
      final t = (charge - born) / .8;
      if (t <= 0 || t >= 1) continue;
      paint.color = const Color(0xFFD9C6A2).withValues(alpha: .30 * (1 - t));
      canvas.drawCircle(
        Offset(
          size.width * (.02 + (born / 1.5) * .5 + scatter(i, 32) * .14),
          size.height * (ground + scatter(i, 33) * .2 - t * .05),
        ),
        size.height * (.018 + t * .05),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(BattlefieldPainter old) => true;
}
