import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// A place the player's finger passed, and when.
class TouchPoint {
  const TouchPoint(this.at, this.time, {this.starts = false});

  final Offset at;
  final double time;

  /// The finger came down here, so no line leads to it.
  final bool starts;
}

/// Light that follows the finger and fades behind it.
class TouchTrail extends CustomPainter {
  TouchTrail(this.points, this.now);

  final List<TouchPoint> points;
  final double now;

  static const _life = .7;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..blendMode = BlendMode.plus
      ..strokeCap = StrokeCap.round;
    // The glow is one soft line, so that its pieces do not show.
    for (final (oldest, width) in const [(.05, .06), (.45, .11)]) {
      final path = Path();
      var open = false;
      for (final point in points) {
        if (1 - (now - point.time) / _life < oldest) continue;
        if (open && !point.starts) {
          path.lineTo(point.at.dx, point.at.dy);
        } else {
          path.moveTo(point.at.dx, point.at.dy);
          open = true;
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..blendMode = BlendMode.plus
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = size.height * width
          ..color = Palette.lamp.withValues(alpha: .42)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.height * .022),
      );
    }
    for (final (i, point) in points.indexed) {
      final left = 1 - (now - point.time) / _life;
      if (left <= 0 || left > 1) continue;
      final from = i == 0 || point.starts ? point.at : points[i - 1].at;
      for (final (width, color) in [
        (.040, Palette.lamp.withValues(alpha: .5 * left)),
        (.018, Colors.white.withValues(alpha: left)),
      ]) {
        canvas.drawLine(
          from,
          point.at,
          paint
            ..strokeWidth = size.height * width * (.3 + .7 * left)
            ..color = color,
        );
      }
      // Sparks fly off the line.
      final angle = i * 2.4;
      canvas.drawCircle(
        point.at +
            Offset(cos(angle), sin(angle)) * size.height * .16 * (1 - left),
        size.height * .010 * left,
        paint..color = Colors.white.withValues(alpha: left),
      );
    }
  }

  @override
  bool shouldRepaint(TouchTrail old) => true;
}

/// The light next to the commander that is pushed towards the fog, with a hand
/// showing how.
class PushLight extends StatelessWidget {
  const PushLight({
    required this.pushed,
    required this.wave,
    required this.onPush,
    super.key,
  });

  /// 0–1.
  final double pushed;

  /// Runs from 0 to 1 again and again.
  final double wave;

  /// For keyboards and screen readers. Fingers push the light instead.
  final VoidCallback onPush;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final h = box.maxHeight;
      final size = (h * .24).clamp(72.0, 150.0);
      final x = box.maxWidth * (.50 + .20 * pushed);
      final y = h * .52;
      final slide = Curves.easeInOut.transform((wave / .7).clamp(0.0, 1.0));
      final idle = pushed == 0;
      return Focus(
        autofocus: true,
        onKeyEvent: (_, event) {
          if (event is! KeyDownEvent ||
              ![
                LogicalKeyboardKey.enter,
                LogicalKeyboardKey.space,
                LogicalKeyboardKey.arrowRight,
              ].contains(event.logicalKey)) {
            return KeyEventResult.ignored;
          }
          onPush();
          return KeyEventResult.handled;
        },
        child: Stack(
          children: [
            for (var i = 0; i < 3; i++)
              Positioned(
                left: x + size * (.52 + i * .34),
                top: y - size * .28,
                child: Opacity(
                  opacity: .25 + .75 * max(0, sin((wave - i * .14) * 2 * pi)),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: size * .56,
                    color: Palette.lamp,
                  ),
                ),
              ),
            Positioned(
              left: x - size / 2,
              top: y - size / 2,
              child: Semantics(
                button: true,
                label: 'Orduyu ileri sür',
                onTap: onPush,
                child: Transform.scale(
                  scale: 1 + .07 * sin(wave * 2 * pi) + .25 * pushed,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white,
                          Color(0xFFFFE3A0),
                          Color(0xCCFFC145),
                          Color(0x00FFC145),
                        ],
                        stops: [0, .28, .52, 1],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (idle)
              Positioned(
                left: x - size * .12 + slide * size * 1.3,
                top: y + size * .02,
                child: Opacity(
                  opacity: wave > .7 ? 1 - (wave - .7) / .3 : 1,
                  child: _Hand(size * .62),
                ),
              ),
          ],
        ),
      );
    },
  );
}

/// A hand wiping over the guardian until the player joins in.
class WipeHand extends StatelessWidget {
  const WipeHand({required this.wave, required this.wiped, super.key});

  final double wave;
  final double wiped;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Align(
      alignment: Alignment(
        .62 + .20 * sin(wave * 2 * pi),
        .12 + .10 * sin(wave * 4 * pi),
      ),
      child: Opacity(
        opacity: (1 - wiped * 1.6).clamp(0, 1),
        child: const _Hand(58),
      ),
    ),
  );
}

class _Hand extends StatelessWidget {
  const _Hand(this.size);

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Icon(
      Icons.touch_app_rounded,
      size: size,
      color: Colors.white,
      shadows: const [Shadow(blurRadius: 10, color: Palette.ink)],
    ),
  );
}
