import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../domain/question.dart';
import 'read_aloud.dart';
import 'theme.dart';

/// Returns zero when motion is turned off.
Duration pace(BuildContext context, int ms) =>
    Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : ms);

/// A chunky game button that sinks when pressed.
class GameButton extends StatefulWidget {
  const GameButton({
    required this.child,
    required this.onTap,
    this.color = Palette.lamp,
    this.ink = Palette.ink,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.sound = Sfx.tap,
    super.key,
  });

  GameButton.text(
    String text, {
    required this.onTap,
    this.color = Palette.lamp,
    this.ink = Palette.ink,
    this.sound = Sfx.tap,
    super.key,
  }) : padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
       child = Text(
         text,
         textAlign: TextAlign.center,
         style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
       );

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color ink;
  final EdgeInsets padding;

  /// Sound made on tap. Null for buttons that play their own.
  final Sfx? sound;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  static const _depth = 6.0;
  var _down = false;

  void _tap() {
    if (widget.sound case final sound?) GameAudio.instance.play(sound);
    widget.onTap?.call();
  }

  void _press(bool down) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    final edge = Color.lerp(color, Colors.black, .42)!;
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      child: FocusableActionDetector(
        enabled: widget.onTap != null,
        mouseCursor: SystemMouseCursors.click,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _tap(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap == null ? null : _tap,
          onTapDown: widget.onTap == null ? null : (_) => _press(true),
          onTapUp: widget.onTap == null ? null : (_) => _press(false),
          onTapCancel: widget.onTap == null ? null : () => _press(false),
          child: AnimatedContainer(
            duration: pace(context, 70),
            margin: EdgeInsets.only(top: _down ? _depth : 0),
            padding: EdgeInsets.only(bottom: _down ? 0 : _depth),
            decoration: BoxDecoration(
              color: edge,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x59000000),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: AnimatedContainer(
              duration: pace(context, 220),
              constraints: const BoxConstraints(minHeight: 50),
              padding: widget.padding,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(color, Colors.white, .22)!,
                    color,
                    Color.lerp(color, Colors.black, .08)!,
                  ],
                ),
                border: Border.all(
                  color: Color.lerp(color, Colors.white, .45)!,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: widget.ink, height: 1.15),
                // Hug the content instead of filling the free space.
                child: Center(heightFactor: 1, child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round button that turns sound on and off.
class SoundButton extends StatelessWidget {
  const SoundButton({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: GameAudio.instance.muted,
    builder: (_, muted, _) => IconButton(
      tooltip: muted ? 'Sesi aç' : 'Sesi kapat',
      onPressed: GameAudio.instance.toggleMute,
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xD90D242B),
        foregroundColor: Palette.paper,
        side: const BorderSide(color: Color(0x66FFC145), width: 1.5),
        minimumSize: const Size(46, 46),
      ),
      icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
    ),
  );
}

/// Shared background of the side panels.
class GamePanel extends StatelessWidget {
  const GamePanel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xEB1E4852), Color(0xF20D242B)],
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Palette.lamp, width: 2),
      boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 20)],
    ),
    child: child,
  );
}

/// The parchment a question is written on.
class Parchment extends StatelessWidget {
  const Parchment({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: const RadialGradient(
        radius: 1.3,
        colors: [Color(0xFFFFF7E1), Color(0xFFF3E2BA), Color(0xFFDDBF85)],
        stops: [0, .7, 1],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFF7A5228), width: 3),
      boxShadow: const [
        BoxShadow(
          color: Color(0x80000000),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    ),
    padding: const EdgeInsets.all(4),
    child: Container(
      padding: const EdgeInsets.fromLTRB(14, 7, 14, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0x66A8772F), width: 1.5),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Palette.ink),
        child: child,
      ),
    ),
  );
}

/// Round portrait of Mürekkep, the crow, with a speech bubble.
class CrowSays extends StatelessWidget {
  const CrowSays(this.text, {this.bar, super.key});

  final String text;
  final HintBar? bar;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: CrowVoice(
      text,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Palette.lamp, width: 3),
              gradient: const RadialGradient(
                colors: [Color(0xFF7FA9A6), Palette.night],
              ),
            ),
            child: ClipOval(
              child: Transform.scale(
                scale: 2.1,
                alignment: const Alignment(.62, -.86),
                child: Image.asset(
                  'assets/images/crow.webp',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
              decoration: const BoxDecoration(
                color: Palette.paper,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    text,
                    style: const TextStyle(
                      color: Palette.ink,
                      fontSize: 16,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (bar case final b?) ...[
                    const SizedBox(height: 8),
                    FractionBar(b),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class FractionBar extends StatelessWidget {
  const FractionBar(this.bar, {super.key});

  final HintBar bar;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${bar.parts} eşit parçadan ${bar.first + bar.second} tanesi boyalı',
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: bar.parts.toDouble()),
      duration: pace(context, 900),
      builder: (_, shown, _) => Row(
        children: [
          for (var i = 0; i < bar.parts; i++)
            Expanded(
              child: Container(
                height: 22,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  color: i >= shown
                      ? const Color(0xFFE2D6B8)
                      : i < bar.first
                      ? Palette.lamp
                      : i < bar.first + bar.second
                      ? const Color(0xFF3FA7A0)
                      : const Color(0xFFE2D6B8),
                  border: Border.all(color: Palette.ink, width: 1.5),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Scraps of banner that rain down when a castle is freed.
class Confetti extends CustomPainter {
  Confetti(this.t);

  final double t;

  static const _colors = [
    Palette.lamp,
    Palette.brick,
    Palette.meadow,
    Color(0xFF3FA7A0),
    Palette.paper,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final rng = Random(3);
    for (var i = 0; i < 90; i++) {
      final x = rng.nextDouble();
      final delay = rng.nextDouble() * .35;
      final local = ((t - delay) / .65).clamp(0.0, 1.0);
      final spin = rng.nextDouble() * 6;
      final w = 6 + rng.nextDouble() * 6;
      if (local == 0 || local == 1) continue;
      canvas
        ..save()
        ..translate(
          x * size.width + sin(local * 9 + spin) * 18,
          (local * 1.15 - .1) * size.height,
        )
        ..rotate(spin + local * 7);
      canvas
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: w,
            height: w * .6 * cos(local * 20 + spin).abs(),
          ),
          Paint()..color = _colors[i % _colors.length],
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(Confetti old) => old.t != t;
}

class Stars extends StatelessWidget {
  const Stars({required this.count, this.size = 36, super.key});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '3 yıldızın $count tanesi',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: pace(context, 700 + i * 350),
            curve: Interval(i * .28, 1, curve: Curves.elasticOut),
            builder: (_, t, child) => Transform.scale(scale: t, child: child),
            child: Icon(
              i < count ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: i < count ? Palette.lamp : Palette.fog,
            ),
          ),
      ],
    ),
  );
}
