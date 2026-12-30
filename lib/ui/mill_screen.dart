import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/gears.dart';
import '../data/progress_store.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'read_aloud.dart';
import 'room.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// Inside the mill. The player turns the big gear with a finger as often as
/// the sum says, and then the small one shows whether it was right.
class MillScreen extends StatefulWidget {
  const MillScreen({required this.store, this.random, super.key});

  final ProgressStore store;
  final Random? random;

  static const most = 9;

  @override
  State<MillScreen> createState() => _MillScreenState();
}

class _MillScreenState extends State<MillScreen>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(vsync: this);
  late final _random = widget.random ?? Random();
  late GearTask _task = gearTaskFor(_progress.grade!, _random);

  /// Turns of the big gear.
  double _turns = 0;
  double? _finger;
  var _misses = 0;
  var _running = false;
  bool? _right;

  Progress get _progress => widget.store.value;
  int get _whole => _turns.round();

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  void _drag(Offset at, Offset centre) {
    if (_running || _right != null || _misses > 1) return;
    final angle = (at - centre).direction;
    final last = _finger;
    _finger = angle;
    if (last == null) return;
    var step = angle - last;
    if (step > pi) step -= 2 * pi;
    if (step < -pi) step += 2 * pi;
    final before = _turns.floor();
    setState(
      () => _turns = (_turns + step / (2 * pi)).clamp(
        0,
        MillScreen.most.toDouble(),
      ),
    );
    if (_turns.floor() != before) GameAudio.instance.play(Sfx.wheel);
  }

  void _step(int by) {
    GameAudio.instance.play(Sfx.wheel);
    setState(() => _turns = (_whole + by).clamp(0, MillScreen.most).toDouble());
  }

  /// The gears run from the start, so that both counts can be watched.
  Future<void> _start() async {
    final turns = _whole;
    setState(() {
      _running = true;
      _turns = turns.toDouble();
    });
    GameAudio.instance.play(Sfx.march);
    if (!MediaQuery.disableAnimationsOf(context)) {
      _run.duration = Duration(milliseconds: 700 + 420 * turns);
      try {
        await _run.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    final right = turns == _task.turns;
    if (right) {
      _pay(right: _misses == 0);
    } else {
      GameAudio.instance.play(Sfx.wrong);
    }
    setState(() {
      _running = false;
      if (!right) _misses++;
    });
  }

  void _pay({required bool right}) {
    widget.store.update((now) => now.turnGears(right: right));
    GameAudio.instance
      ..play(Sfx.victory)
      ..play(Sfx.coins);
    setState(() => _right = right);
  }

  void _again() => setState(() {
    _task = gearTaskFor(_progress.grade!, _random);
    _turns = 0;
    _misses = 0;
    _right = null;
  });

  @override
  Widget build(BuildContext context) => Room(
    building: Building.mill,
    align: .1,
    gold: _progress.gold,
    advice: _right != null
        ? _right!
              ? 'Değirmen tıkır tıkır! ${Progress.gearGold} altın kazandın.'
              : 'Şimdi oldu, taşlar dönüyor! 1 altın kazandın.'
        : _misses == 1
        ? '${_task.hint} Bir hakkın daha var!'
        : _misses > 1
        ? 'Birlikte bakalım: ${_task.solution}'
        : null,
    bottom: _bottom(),
    children: (space) => [
      _gears(space),
      if (_right == null && _misses == 0) _question(space),
    ],
  );

  Widget _question(RoomSpace space) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(70, 8, 90, 0),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: space.screen.height * .34,
        ),
        child: Parchment(
          child: SingleChildScrollView(
            child: ReadAloud(
              _task.text,
              child: Text(
                _task.text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17.5,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _gears(RoomSpace space) => AnimatedBuilder(
    animation: _run,
    builder: (_, _) {
      final Size(width: w, height: h) = space.screen;
      final turned = _running
          ? _whole * Curves.easeInOut.transform(_run.value)
          : _turns;
      // Both gears share one size of teeth.
      final unit = min(h * .40, w * .36) / (_task.big + _task.small) / 1.06;
      final big = _task.big * unit;
      final small = _task.small * unit;
      final middle = h * .545;
      final left = w / 2 - small;
      final right = left + big + small;
      // Half a tooth further, so that teeth meet gaps.
      final ratio = _task.big / _task.small;
      final open = !_running && _right == null && _misses < 2;
      final centre = Offset(left, middle);
      return Stack(
        fit: StackFit.expand,
        children: [
          _gear(Offset(right, middle), small, _task.small, -turned * ratio),
          _gear(centre, big, _task.big, turned),
          Positioned.fromRect(
            rect: Rect.fromCircle(center: centre, radius: big * 1.12),
            child: Semantics(
              label: 'Büyük çark, $_whole tur',
              increasedValue: '${_whole + 1}',
              decreasedValue: '${max(0, _whole - 1)}',
              value: '$_whole',
              onIncrease: open ? () => _step(1) : null,
              onDecrease: open ? () => _step(-1) : null,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) {
                  _finger = null;
                  _drag(event.localPosition, Offset.zero + _half(big));
                },
                onPointerMove: (event) =>
                    _drag(event.localPosition, _half(big)),
                // It clicks into place after whole turns.
                onPointerUp: (_) {
                  if (open) setState(() => _turns = _whole.toDouble());
                },
              ),
            ),
          ),
          _count(
            Offset(left - big * 1.12 - 58, middle),
            'Büyük',
            turned.round(),
          ),
          if (_running || _right != null || _misses > 0)
            _count(
              Offset(right + small * 1.25 + 58, middle),
              'Küçük',
              null,
              (turned * ratio),
            ),
        ],
      );
    },
  );

  static Offset _half(double radius) => Offset(radius * 1.12, radius * 1.12);

  Widget _gear(Offset centre, double radius, int teeth, double turns) {
    // In the picture the gear reaches 1.3 times its radius.
    final size = radius * 2.6;
    return Positioned(
      left: centre.dx - size / 2,
      top: centre.dy - size / 2,
      width: size,
      height: size,
      child: Transform.rotate(
        angle: turns * 2 * pi,
        child: SheetPicture(
          'gears',
          columns: gearSizes.length,
          column: gearSizes.indexOf(teeth),
        ),
      ),
    );
  }

  Widget _count(Offset at, String name, int? turns, [double? exact]) {
    final value = turns != null
        ? '$turns'
        : exact! == exact.roundToDouble()
        ? '${exact.round()}'
        : exact.toStringAsFixed(1).replaceAll('.', ',');
    return Positioned(
      left: at.dx - 55,
      top: at.dy - 14,
      width: 110,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SignTag('$name: $value tur', bright: true),
      ),
    );
  }

  Widget _bottom() {
    if (_right != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 190,
            child: GameButton.text('Yeni çark', onTap: _again),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 190,
            child: GameButton.text(
              'Köye dön',
              color: const Color(0xFFE9D8AE),
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      );
    }
    if (_misses > 1) {
      return SizedBox(
        width: 220,
        child: GameButton.text(
          'Anladım',
          onTap: _running
              ? null
              : () {
                  setState(() => _turns = _task.turns.toDouble());
                  _pay(right: false);
                },
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final by in [-1, 1])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: by < 0 ? 'Bir tur geri' : 'Bir tur ileri',
              onPressed: _running ? null : () => _step(by),
              style: IconButton.styleFrom(
                backgroundColor: Palette.paper,
                foregroundColor: Palette.ink,
                minimumSize: const Size(48, 48),
              ),
              icon: Icon(
                by < 0 ? Icons.rotate_left_rounded : Icons.rotate_right_rounded,
              ),
            ),
          ),
        SizedBox(
          width: 210,
          child: GameButton.text(
            'Değirmeni çalıştır',
            sound: null,
            onTap: _whole == 0 || _running ? null : _start,
          ),
        ),
      ],
    );
  }
}
