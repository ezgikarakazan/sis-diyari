import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../audio/voice.dart';
import '../domain/battle.dart';
import '../domain/companion.dart';
import '../domain/question.dart';
import 'arrange_board.dart';
import 'battlefield.dart';
import 'game_widgets.dart';
import 'giant_moves.dart';
import 'read_aloud.dart';
import 'theme.dart';
import 'touch_light.dart';
import 'world.dart';

/// The face-off with a region's guardian. The player picks how hard to strike,
/// answers, and after each right answer pushes the army forward by hand. It runs
/// in and strikes while the player wipes some of the guardian's fog away. When none is left the army charges.
///
/// At the castle gate, and in practice, there is a single question instead.
class DuelView extends StatefulWidget {
  const DuelView({
    required this.battle,
    required this.onWon,
    required this.onContinue,
    this.onAnswered,
    this.onUnitCalled,
    this.practice = false,
    this.scene,
    super.key,
  });

  final Battle battle;

  /// One question and out, without a guardian.
  final bool practice;

  /// Shown instead of the battlefield. There is no fight then: a right answer
  /// is simply enough.
  final Widget? scene;

  /// Called when the region, the gate or the practice question is won and the
  /// charge has ended.
  final VoidCallback onWon;

  /// Called once the solution has been read and this fight cannot go on.
  final VoidCallback onContinue;

  /// Called right after every answer.
  final ValueChanged<AnswerResult>? onAnswered;

  /// Called when a unit has helped, which may add a shield.
  final VoidCallback? onUnitCalled;

  @override
  State<DuelView> createState() => _DuelViewState();
}

class _DuelViewState extends State<DuelView> with TickerProviderStateMixin {
  late final _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  /// The charge. [BattlefieldPainter.chargeSeconds] turns its value into seconds.
  late final _charge = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: (BattlefieldPainter.chargeSeconds * 1000).round(),
    ),
  );

  /// The fight after a right answer. [BattlefieldPainter.raidSeconds] turns its
  /// value into seconds.
  late final _strike = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: (BattlefieldPainter.raidSeconds * 1000).round(),
    ),
  );

  /// Runs while the player's hand is needed or can join in.
  late final _touch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  final _trail = <TouchPoint>[];

  /// Waiting for the player to push the army forward.
  Completer<void>? _launch;

  /// How far the light has been pushed, 0–1.
  double _pushed = 0;

  /// Waiting for the player to wipe the fog away.
  Completer<void>? _wipe;

  /// How much of it is gone, 0–1.
  double _wiped = 0;
  double _wipeTick = 0;
  double _soundAt = -1;

  /// The giant's own move, which the player has to answer by hand.
  Completer<void>? _giantMove;
  final _stance = GiantStance();

  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  Question get _question => widget.battle.question!;
  late final bool _gate = widget.battle.atGate && !widget.practice;

  /// A guardian to wear down, rather than a single question.
  late final bool _siege = !_gate && !widget.practice;
  late final int _army = widget.battle.army;
  late final int _region = widget.battle.steps;
  late final int _full = widget.battle.guardian;
  late int _left = widget.battle.guardianLeft;

  /// The fog before and after the latest right answer.
  late int _before = _left;
  late int _after = _left;

  /// The guardian's helpers thin out along with its fog.
  int _foggies(int left) => _gate
      ? 8 + 6 * left
      : _siege
      ? 4 + (16 * left / _full).ceil()
      : 10;

  bool get _picking =>
      _siege &&
      !_correct &&
      _waiting == null &&
      _battle.phase == BattlePhase.choosing;
  late final double _light = widget.battle.steps / BattleRules.pathLength * .5;
  final _scroll = ScrollController();

  /// Picked, but not yet revealed as right or wrong.
  String? _waiting;
  bool _correct = false;
  int _tens = 0;
  int _ones = 0;

  Battle get _battle => widget.battle;
  bool get _failed => _battle.phase == BattlePhase.solution;
  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still) {
      _enter.value = 1;
    } else if (_enter.value == 0) {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _calledOver?.cancel();
    _enter.dispose();
    _charge.dispose();
    _strike.dispose();
    _touch.dispose();
    _shake.dispose();
    _stance.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// What plays at which second of the charge.
  static const _cues = [
    (0.0, Sfx.horn),
    (.15, Sfx.charge),
    (BattlefieldPainter.clash, Sfx.clash),
    (BattlefieldPainter.cheerFrom, Sfx.victory),
  ];
  var _cue = 0;

  /// The same for the fight after a right answer.
  static const _raidCues = [
    (0.0, Sfx.arrow),
    (.15, Sfx.charge),
    (BattlefieldPainter.raidMeet, Sfx.clash),
    (BattlefieldPainter.raidBlow, Sfx.clash),
  ];
  var _raidCue = 0;

  @override
  void initState() {
    super.initState();
    _charge.addListener(() {
      while (_charge.isAnimating &&
          _cue < _cues.length &&
          _seconds >= _cues[_cue].$1) {
        GameAudio.instance.play(_cues[_cue++].$2);
      }
    });
    // The army slowly wins on its own, so nobody gets stuck.
    _touch.addListener(() {
      final now = _now;
      if (_wipe != null) _addWipe((now - _wipeTick).clamp(0, .1) / 7);
      _wipeTick = now;
    });
    _strike.addListener(() {
      if (!_strike.isAnimating) return;
      while (_raidCue < _raidCues.length && _raid >= _raidCues[_raidCue].$1) {
        GameAudio.instance.play(_raidCues[_raidCue++].$2);
      }
      if (_raid >= BattlefieldPainter.raidBlow && _left != _after) {
        setState(() => _left = _after);
      }
    });
  }

  Future<void> _answer(String choice) async {
    if (_waiting != null || _correct || _failed) return;
    setState(() => _waiting = choice);
    GameAudio.instance.play(Sfx.select);
    if (!_still) {
      await Future<void>.delayed(const Duration(milliseconds: 850));
      if (!mounted) return;
    }
    Voice.instance.stop();
    final result = _battle.answer(choice);
    widget.onAnswered?.call(result);
    setState(() {
      _waiting = null;
      _correct = result == AnswerResult.correct;
    });
    GameAudio.instance.play(
      !_correct
          ? Sfx.wrong
          : _question.lock
          ? Sfx.unlock
          : Sfx.correct,
    );
    if (_correct) {
      final left =
          _battle.phase == BattlePhase.won ||
              !_siege && !_gate ||
              _battle.steps > _region
          ? 0
          : _battle.guardianLeft;
      _before = _left;
      _after = left;
      // The last answer empties the bar at once and leads into the charge.
      if (left == 0) setState(() => _left = 0);
      if (!_still) {
        await Future<void>.delayed(
          Duration(milliseconds: _siege && left == 0 ? 900 : 500),
        );
        if (!mounted) return;
      }
      if (widget.scene != null) {
        if (!_still) await Future<void>.delayed(const Duration(seconds: 1));
        if (mounted) widget.onWon();
        return;
      }
      if (!_still && !await _pushOff()) return;
      if (left > 0) return _fight();
      if (!_still) {
        GameAudio.instance.music(null);
        await _charge.forward(from: 0).orCancel.catchError((_) {});
        if (!mounted) return;
      }
      widget.onWon();
      return;
    }
    if (_still) return;
    _shake.forward(from: 0);
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  /// The army fights the guardian, then the next blow can be chosen.
  Future<void> _fight() async {
    if (!_still) {
      _raidCue = 0;
      _strike.value = 0;
      await _strike
          .animateTo(
            BattlefieldPainter.raidHold / BattlefieldPainter.raidSeconds,
          )
          .orCancel
          .catchError((_) {});
      if (!mounted) return;
      if (_gate) {
        final move = Completer<void>();
        setState(() => _giantMove = move);
        await move.future;
        if (!mounted) return;
        setState(() => _giantMove = null);
      } else {
        _wiped = 0;
        final wipe = _wipe = Completer<void>();
        await wipe.future;
        if (!mounted) return;
      }
      await _strike.forward().orCancel.catchError((_) {});
      if (!mounted) return;
      _rest();
    }
    setState(() {
      _left = _after;
      _strike.value = 0;
      _wiped = 0;
      _correct = false;
      if (!_gate) return;
      // The giant whispers its next riddle right away.
      _battle.openGate();
      _renew();
      if (!_still) {
        unawaited(_enter.forward(from: .3).orCancel.catchError((_) {}));
      }
    });
  }

  /// The answers of a new question start untouched.
  void _renew() {
    _tens = _ones = 0;
    _board = GlobalKey();
  }

  double get _now => (_touch.lastElapsedDuration?.inMicroseconds ?? 0) / 1e6;

  /// Lets the player send the army off. False when the screen is gone.
  Future<bool> _pushOff() async {
    final launch = Completer<void>();
    setState(() {
      _pushed = 0;
      _launch = launch;
    });
    _trail.clear();
    _soundAt = -1;
    _touch.repeat();
    await launch.future;
    return mounted;
  }

  void _go() {
    final launch = _launch;
    if (launch == null) return;
    setState(() {
      _launch = null;
      _pushed = 1;
    });
    launch.complete();
  }

  void _rest() {
    _touch.stop();
    _trail.clear();
  }

  void _addWipe(double amount) {
    final wipe = _wipe;
    if (wipe == null) return;
    _wiped = min(1, _wiped + amount);
    if (_wiped < 1) return;
    _wipe = null;
    wipe.complete();
  }

  void _down(PointerDownEvent event) {
    if (_launch != null || !_touch.isAnimating) return;
    _trail.add(TouchPoint(event.localPosition, _now, starts: true));
    _addWipe(.06);
  }

  void _drag(PointerMoveEvent event) {
    if (!_touch.isAnimating || !event.down) return;
    final width = context.size!.width;
    if (_launch != null) {
      _pushed = (_pushed + event.delta.dx / (width * .26)).clamp(0.0, 1.0);
      if (_pushed == 1) _go();
      return;
    }
    if (_strike.value == 0 && _charge.value == 0) return;
    _trail.add(TouchPoint(event.localPosition, _now));
    if (_trail.length > 60) _trail.removeAt(0);
    _addWipe(event.delta.distance / (width * 2.6));
    if (_now - _soundAt > .45) {
      _soundAt = _now;
      GameAudio.instance.play(Sfx.arrow);
    }
  }

  void _up(PointerEvent event) {
    if (_launch != null) _pushed = 0;
  }

  void _pick(Difficulty difficulty) => setState(() {
    _battle.choose(difficulty);
    _arrived = true;
    _renew();
    GameAudio.instance.play(Sfx.tap);
    if (!_still) _enter.forward(from: .3);
  });

  void _understood() {
    if (_siege) _battle.continueAfterSolution();
    if (_picking) {
      setState(() {});
    } else {
      widget.onContinue();
    }
  }

  /// Both sides have taken their places once; questions do not repeat it.
  var _arrived = false;

  double _part(double begin, double end, [Curve curve = Curves.easeOutBack]) =>
      Interval(begin, end, curve: curve).transform(_enter.value);

  /// Players who do not want to watch a fight can tap past it.
  void _skip() {
    if (_charge.isAnimating && _charge.value > .12) _charge.value = 1;
    if (_strike.isAnimating && _raid > BattlefieldPainter.raidBlow + .3) {
      _strike.value = 1;
    }
  }

  double get _raid => _strike.value * BattlefieldPainter.raidSeconds;
  double get _seconds => _charge.value * BattlefieldPainter.chargeSeconds;

  @override
  Widget build(BuildContext context) => GestureDetector(
    // Only a shortcut, so screen readers need not hear about it.
    excludeFromSemantics: true,
    onTap: _skip,
    child: Listener(
      onPointerDown: _down,
      onPointerMove: _drag,
      onPointerUp: _up,
      onPointerCancel: _up,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _enter,
          _charge,
          _shake,
          _strike,
          _touch,
          _stance,
        ]),
        builder: (context, _) {
          final clash = (_seconds - BattlefieldPainter.clash).abs() < .5
              ? sin(_seconds * 60) * 3
              : 0.0;
          final hit = _raid > 0
              ? [BattlefieldPainter.raidMeet, BattlefieldPainter.raidBlow]
                    .map((at) => _raid - at)
                    .where((t) => t > 0 && t < .4)
                    .fold(0.0, (_, t) => sin(t * 60) * 4 * (1 - t / .4))
              : 0.0;
          return Transform.translate(
            offset: Offset(
              sin(_shake.value * pi * 7) * 8 * (1 - _shake.value) + clash + hit,
              clash * .6,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                widget.scene ??
                    LayoutBuilder(builder: (_, box) => _field(box.biggest)),
                if (_raid > 0) ...[
                  _flash(
                    BattlefieldPainter.raidMeet,
                    90,
                    const Alignment(.36, .3),
                  ),
                  _flash(
                    BattlefieldPainter.raidBlow,
                    240,
                    const Alignment(.58, .12),
                  ),
                ],
                _shout(),
                if ((_siege || _gate) && _charge.value == 0) _guardianBar(),
                if (!_charge.isAnimating &&
                    _charge.value == 0 &&
                    _strike.value == 0 &&
                    _launch == null)
                  SafeArea(
                    minimum: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                    child: LayoutBuilder(
                      builder: (_, box) => _panels(box.biggest),
                    ),
                  ),
                if (_touch.isAnimating)
                  IgnorePointer(
                    child: CustomPaint(painter: TouchTrail(_trail, _now)),
                  ),
                if (_launch != null)
                  PushLight(pushed: _pushed, wave: _touch.value, onPush: _go),
                if (_wipe != null) WipeHand(wave: _touch.value, wiped: _wiped),
                if (_launch != null || _wipe != null) _coach(),
                if (_giantMove != null)
                  GiantMoveView(
                    // Fog balls after the first riddle, stamps after the next.
                    move: _after > 1 ? GiantMove.fogBalls : GiantMove.stomps,
                    stance: _stance,
                    onStomp: () => _shake.forward(from: 0),
                    onDone: _giantMove!.complete,
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _field(Size size) {
    final arrive = _arrived ? 1.0 : _part(0, .7, Curves.easeOutCubic);
    final leap = _leap;
    // Thrown back by the blow; before that it leans into the army.
    final hurt =
        sin(((_raid - BattlefieldPainter.raidBlow) / .7).clamp(0.0, 1.0) * pi) *
            .06 -
        BattlefieldPainter.shoveAt(_raid) * .07 +
        (_raid > BattlefieldPainter.raidMeet &&
                _raid < BattlefieldPainter.raidReturn
            ? sin(_raid * 22 + _now * 30) * (.004 + .006 * _wiped)
            : 0);
    final run = Curves.easeInOut.transform((_seconds / 2).clamp(0.0, 1.0));
    final camera = .22 + run * .30;
    final view = WorldFrame(size, camera: camera);
    final win = (_seconds - BattlefieldPainter.cheerFrom).clamp(0.0, 1.0);
    final shove = _failed || _battle.hintVisible && !_picking
        ? .45 + sin(_shake.value * pi) * .55
        : 0.0;
    // The army leans the way it is pushed, and the fog leans back.
    final lean = _pushed * (1 - ((_raid + _seconds) / .4).clamp(0.0, 1.0));
    final hop = _seconds > .1 && _seconds < 1.9
        ? sin(_seconds * 13).abs() * .035
        : win > 0
        ? sin(_seconds * 8).abs() * .05
        : _raid > .1 && _raid < BattlefieldPainter.raidMeet
        ? sin(_raid * 13).abs() * .03
        : 0.0;
    final light = _light + win * .22;
    return World(
      light: light,
      fog: .7 * (1 - win * .6),
      camera: camera,
      crowd: (seconds) => BattlefieldPainter(
        seconds: seconds,
        army: _army,
        foggies: _foggies(_correct ? _before : _left),
        standing: _foggies(_after),
        raid: _raid,
        light: light,
        charge: _seconds,
        shove: shove - lean * .9,
        jump: _stance.jump,
        enter: arrive,
        ground: .60 + run * .08,
      ),
      actors: [
        // Whoever whispers the riddles hides behind the giant.
        if (_gate)
          Placed(
            Actor.keeper,
            foot: view.at(.97 + (1 - arrive) * .2, .70),
            height: .40 * view.scale,
            opacity: 1 - win,
            flip: true,
          ),
        if (!widget.practice)
          Placed(
            _gate ? Actor.giant : Actor.foggy,
            foot: view.at(
              (_gate ? .80 : .82) +
                  (1 - arrive) * .3 +
                  hurt -
                  shove * .05 -
                  run * .08 +
                  (_seconds > BattlefieldPainter.clash
                      ? sin(_seconds * 9) * .012
                      : 0),
              (_gate ? .88 : .82) + run * .08,
            ),
            // It shrinks a little with every blow.
            height:
                (_gate ? .88 : .50 + .16 * _left / _full) *
                (1 - win * .3) *
                view.scale,
            opacity: 1 - win,
            flip: !_gate,
            frame: _seconds > BattlefieldPainter.clash + .6
                ? GiantStance.dizzy
                : _giantMove == null && shove > .5
                ? GiantStance.stomping
                : _stance.pose,
          ),
        Placed(
          Actor.commander,
          foot: view.at(
            .37 -
                (1 - arrive) * .6 -
                shove * .03 +
                lean * .05 +
                run * .14 +
                leap * .31,
            .83 + run * .09 - hop - _jump * .13 - _stance.jump * .20,
          ),
          height: .47 * view.scale,
        ),
        if (_battle.companion case final companion? when !widget.practice)
          Placed(
            Actor.of(companion),
            foot: view.at(
              .285 -
                  (1 - arrive) * .7 -
                  shove * .04 +
                  lean * .06 +
                  run * .13 +
                  leap * .27,
              // The owl flies over the army, the fox runs in front of it.
              (companion == Companion.owl ? .60 : .87) +
                  run * .08 -
                  hop * 1.3 -
                  _jump * .08 -
                  _stance.jump * .15,
            ),
            height: (companion == Companion.owl ? .19 : .21) * view.scale,
            phase: 1.3,
          ),
      ],
    );
  }

  /// How close the commander is to the guardian, 0–1. He runs in with the army,
  /// leaps for the blow and falls back.
  double get _leap {
    const blow = BattlefieldPainter.raidBlow;
    double part(double from, double to, Curve curve) =>
        curve.transform(((_raid - from) / (to - from)).clamp(0.0, 1.0));
    return (part(.1, BattlefieldPainter.raidMeet, Curves.easeInOut) * .35 +
            part(blow - .4, blow, Curves.easeIn) * .65) *
        (1 - part(BattlefieldPainter.raidReturn, 4.2, Curves.easeInOut));
  }

  /// The arc of the commander's leap, 0–1.
  double get _jump => sin(
    ((_raid - BattlefieldPainter.raidBlow + .4) / .6).clamp(0.0, 1.0) * pi,
  );

  /// Light bursting where the lanterns meet the fog.
  Widget _flash(double from, double size, Alignment at) {
    final t = (_raid - from) / .5;
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    return IgnorePointer(
      child: Align(
        alignment: at,
        child: Opacity(
          opacity: 1 - t,
          child: Container(
            width: size * (.5 + t),
            height: size * (.5 + t),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.white, Color(0xAAFFC145), Color(0x00FFC145)],
                stops: [0, .35, 1],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// What the player's hand can do right now.
  Widget _coach() => SafeArea(
    minimum: const EdgeInsets.fromLTRB(12, 6, 12, 12),
    child: Align(
      alignment: Alignment.bottomCenter,
      child: IgnorePointer(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: CrowSays(
            _launch != null
                ? 'Doğru! Şimdi sıra sende: ışığı parmağınla ileri sür!'
                : 'Parmağını muhafızın üstünde gezdir, sisini dağıt!',
          ),
        ),
      ),
    ),
  );

  static const _guardians = [
    'Unutkan Bekçi',
    'Dalgın Dev',
    'Puslu Pençe',
    'Uykucu Gölge',
    'Şaşkın Duman',
    'Karışık Kâhya',
    'Sessiz Fırtına',
    'Büyük Unutkan',
  ];

  String get _name => _gate ? 'Sis Devi' : _guardians[_region];

  /// Name and remaining fog, under the counters on the right.
  Widget _guardianBar() => SafeArea(
    minimum: const EdgeInsets.fromLTRB(12, 0, 12, 0),
    child: Align(
      // The giant's head needs the room on the right.
      alignment: _gate ? Alignment.topLeft : Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.only(top: 56),
        child: Semantics(
          label: '$_name, kalan sis $_left / $_full',
          excludeSemantics: true,
          child: Container(
            width: 206,
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            decoration: BoxDecoration(
              color: const Color(0xD90D242B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Palette.fog, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(
                      end:
                          (_left == _after
                              ? _after
                              : _before - (_before - _after) * _wiped) /
                          _full,
                    ),
                    duration: pace(context, _wipe == null ? 500 : 120),
                    builder: (_, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 13,
                      color: const Color(0xFFB9A7E8),
                      backgroundColor: const Color(0xFF3A3350),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _shout() {
    final text = _seconds > BattlefieldPainter.cheerFrom
        ? 'Zafer!'
        : _seconds > 0 && _seconds < 1.5
        ? 'Hücum!'
        : _raid > BattlefieldPainter.raidBlow &&
              _raid < BattlefieldPainter.raidReturn + .3
        ? (_gate ? 'Dev sarsıldı!' : '−${_before - _after} sis!')
        : _raid > 0
        ? (_raid < BattlefieldPainter.raidMeet ? 'Saldır!' : null)
        : _correct && _seconds == 0 && _launch == null
        ? 'Doğru!'
        : _called != null
        ? '${_called!.label} geldi!'
        : _shake.isAnimating && _giantMove == null
        ? (_failed ? 'Kalkan!' : 'Az kaldı!')
        : null;
    return IgnorePointer(
      child: Align(
        alignment: Alignment(0, _seconds > 0 || _raid > 0 ? -.55 : -.08),
        child: text == null
            ? null
            : TweenAnimationBuilder<double>(
                key: ValueKey(text),
                tween: Tween(begin: .2, end: 1),
                duration: pace(context, 600),
                curve: Curves.elasticOut,
                builder: (_, t, child) =>
                    Transform.scale(scale: t, child: child),
                child: _Shout(text),
              ),
      ),
    );
  }

  /// Question in the sky, answers on the ground, battlefield in between.
  Widget _panels(Size size) {
    // On narrow screens the question drops below the counters.
    final narrow = size.width < 760;
    final side = narrow ? 0.0 : min(236.0, (size.width - 380) / 2);
    // The guardian's bar needs a line of its own there too.
    final bar = !narrow
        ? 0.0
        : _siege
        ? 104.0
        : 50.0;
    if (_picking) return _attacks();
    return Column(
      children: [
        SizedBox(height: bar),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: side),
              child: Transform(
                alignment: Alignment.topCenter,
                transform: Matrix4.diagonal3Values(
                  1,
                  _part(.3, .7, Curves.easeOutCubic).clamp(.001, 1),
                  1,
                ),
                child: Parchment(child: SingleChildScrollView(child: _ask())),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: (size.height - bar) * .56,
            maxWidth: 900,
          ),
          child: SingleChildScrollView(controller: _scroll, child: _bottom()),
        ),
      ],
    );
  }

  /// The three blows to choose from.
  Widget _attacks() => Align(
    alignment: Alignment.bottomCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CrowSays(
              _left == _full
                  ? 'Bölgenin muhafızı bu! Her doğru cevap sisini dağıtır. '
                        'Nasıl vuralım?'
                  : _left <= Difficulty.hard.power
                  ? 'Sisi iyice azaldı Komutanım, son vuruş olabilir!'
                  : 'Güzel gidiyor! Sıradaki vuruşu seç.',
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final d in Difficulty.values) ...[
                  if (d != Difficulty.easy) const SizedBox(width: 10),
                  Expanded(
                    child: _AttackCard(difficulty: d, onTap: () => _pick(d)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );

  /// An English question is read in English, and only its English part.
  bool get _english =>
      _battle.castle.homeOf(_battle.topic ?? '').startsWith('english') &&
      !_question.scene.contains(RegExp('[çğışöüÇĞİŞÖÜ]'));

  Widget _ask() => ReadAloud(
    english: _english,
    _english
        ? _question.scene
        : [
            _question.scene,
            _question.prompt,
            if (!_question.lock)
              for (final (i, choice) in _question.choices.indexed)
                _question.arranged ? '$choice.' : '${'ABCD'[i]}: $choice.',
          ].join(' '),
    child: _asked(),
  );

  Widget _asked() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _question.scene,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 17,
          height: 1.25,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        _question.prompt,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 22,
          height: 1.15,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );

  Widget _bottom() {
    if (_failed) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: CrowSays(
              'Doğru cevap ${_question.answerText}. ${_question.solution}',
              bar: _question.hintBar,
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 150,
            child: GameButton.text('Anladım', onTap: _understood),
          ),
        ],
      );
    }
    final board = _question.lock
        ? _lock()
        : _question.arranged
        ? _arrange()
        : _choices(_battle.hintVisible);
    final helpers = _battle.units.where(_battle.canUse).toList();
    final idle = _waiting == null && !_correct;
    Widget calls(double width) => SizedBox(
      width: width,
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        alignment: WrapAlignment.end,
        children: [
          for (final unit in helpers)
            _UnitButton(unit: unit, onTap: () => _call(unit)),
        ],
      ),
    );
    final Widget answers;
    if (helpers.isEmpty || !idle) {
      answers = board;
    } else if (helpers.length > 2 && MediaQuery.sizeOf(context).width < 700) {
      // Many helpers leave too little room for the answers next to them.
      answers = Column(
        mainAxisSize: MainAxisSize.min,
        children: [calls(double.infinity), const SizedBox(height: 6), board],
      );
    } else {
      answers = Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: board),
          const SizedBox(width: 10),
          // Two next to each other when there are many.
          calls(helpers.length > 2 ? 150 : 72),
        ],
      );
    }
    if (_question.arranged || _long) {
      // These need the full width, so the hint goes above them.
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_battle.hintVisible) ...[
            CrowSays('${_question.hint} Bir hakkın daha var!'),
            const SizedBox(height: 8),
          ],
          answers,
        ],
      );
    }
    if (!_battle.hintVisible) return answers;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: CrowSays(
            '${_question.hint} Bir hakkın daha var!',
            bar: _question.hintBar,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: answers),
      ],
    );
  }

  void _call(Unit unit) {
    setState(() {
      _battle.use(unit);
      if (unit == Unit.engineer) _renew();
      _called = unit;
    });
    GameAudio.instance.play(switch (unit) {
      Unit.archer => Sfx.arrow,
      Unit.shieldBearer => Sfx.shield,
      Unit.rider => Sfx.charge,
      Unit.healer => Sfx.water,
      Unit.engineer => Sfx.wheel,
    });
    widget.onUnitCalled?.call();
    _calledOver?.cancel();
    _calledOver = Timer(const Duration(milliseconds: 1300), () {
      if (mounted) setState(() => _called = null);
    });
  }

  /// Who has just come to help.
  Unit? _called;
  Timer? _calledOver;

  /// Keeps the pieces in place when the layout around the board changes.
  var _board = GlobalKey();

  Widget _arrange() => ArrangeBoard(
    key: _board,
    question: _question,
    tried: _battle.wrongChoices,
    solved: _correct,
    onAnswer: _waiting != null || _correct ? null : _answer,
  );

  /// Too long for half the width that is left beside a hint.
  bool get _long => _question.choices.any((c) => c.length > 12);

  /// Words need more room than numbers do.
  bool get _wordy => _question.choices.any((c) => c.length > 5);

  /// Choices sit in one row, or in two rows of two when they are long or the
  /// hint is open.
  Widget _choices(bool stacked) {
    final perRow = stacked || _wordy ? 2 : 4;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < _question.choices.length; row += perRow) ...[
          if (row > 0) const SizedBox(height: 6),
          Row(
            children: [
              for (var i = row; i < row + perRow; i++) ...[
                if (i > row) const SizedBox(width: 10),
                Expanded(
                  child: Transform.scale(
                    scale: _part(.5 + i * .08, .76 + i * .08).clamp(.001, 2),
                    child: _choice(i),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _choice(int i) {
    final label = _question.choices[i];
    final wrong = _battle.wrongChoices.contains(label);
    final waiting = _waiting == label;
    final right = _correct && label == _question.answer;
    final dim = (_waiting != null && !waiting) || (_correct && !right);
    final color = right
        ? const Color(0xFF3FA35F)
        : wrong
        ? const Color(0xFF5B4A47)
        : waiting
        ? Palette.lamp
        : const Color(0xFF2F7F86);
    final ink = waiting ? Palette.ink : Colors.white;
    return AnimatedOpacity(
      duration: pace(context, 200),
      opacity: dim || wrong ? .5 : 1,
      child: GameButton(
        color: color,
        ink: ink,
        sound: null,
        padding: const EdgeInsets.fromLTRB(9, 9, 12, 9),
        onTap: wrong || _waiting != null || _correct
            ? null
            : () => _answer(label),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: .22),
                ),
                child: right
                    ? const Icon(Icons.check_rounded, size: 24)
                    : wrong
                    ? const Icon(Icons.close_rounded, size: 24)
                    : Text(
                        'ABCD'[i],
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: _wordy ? 18 : 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lock() {
    final value = '$_tens$_ones';
    final tried = _battle.wrongChoices.contains(value);
    final busy = _waiting != null || _correct;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Wheel(
          name: 'Onlar basamağı',
          digit: _tens,
          open: _correct,
          onChanged: busy ? null : (d) => setState(() => _tens = d),
        ),
        const SizedBox(width: 10),
        _Wheel(
          name: 'Birler basamağı',
          digit: _ones,
          open: _correct,
          onChanged: busy ? null : (d) => setState(() => _ones = d),
        ),
        const SizedBox(width: 14),
        Flexible(
          child: SizedBox(
            width: 170,
            child: GameButton.text(
              _waiting != null ? 'Dönüyor…' : 'Kilidi dene',
              sound: null,
              onTap: busy || tried ? null : () => _answer(value),
            ),
          ),
        ),
      ],
    );
  }
}

/// A difficulty, shown as a blow of that strength.
class _AttackCard extends StatelessWidget {
  const _AttackCard({required this.difficulty, required this.onTap});

  final Difficulty difficulty;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GameButton(
    onTap: onTap,
    sound: null,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
    color: switch (difficulty) {
      Difficulty.easy => const Color(0xFF7CC576),
      Difficulty.medium => Palette.lamp,
      Difficulty.hard => const Color(0xFFF08A5D),
    },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          difficulty.label,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              for (var i = 0; i < difficulty.power; i++)
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 20,
                  color: Palette.ink,
                ),
              const SizedBox(width: 6),
              Text(
                '${difficulty.gold} altın',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// A single-digit wheel of the lock on the castle gate.
class _Wheel extends StatelessWidget {
  const _Wheel({
    required this.name,
    required this.digit,
    required this.open,
    required this.onChanged,
  });

  final String name;
  final int digit;
  final bool open;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => Container(
    width: 84,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF6B4A22), Color(0xFFD9A85A), Color(0xFF6B4A22)],
      ),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFF1CE8C), width: 2),
    ),
    child: Column(
      children: [
        _arrow(Icons.keyboard_arrow_up_rounded, 'artır', 1),
        Semantics(
          label: '$name $digit',
          excludeSemantics: true,
          child: Container(
            height: 46,
            alignment: Alignment.center,
            color: open ? const Color(0xFF3FA35F) : Palette.paper,
            child: AnimatedSwitcher(
              duration: pace(context, 180),
              transitionBuilder: (child, t) => ClipRect(
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, .6),
                    end: Offset.zero,
                  ).animate(t),
                  child: child,
                ),
              ),
              child: Text(
                '$digit',
                key: ValueKey(digit),
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 36,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: open ? Colors.white : Palette.ink,
                ),
              ),
            ),
          ),
        ),
        _arrow(Icons.keyboard_arrow_down_rounded, 'azalt', 9),
      ],
    ),
  );

  Widget _arrow(IconData icon, String verb, int change) => MergeSemantics(
    child: Semantics(
      label: '$name $verb',
      // No tooltip, because its bubble would cover the digit.
      child: IconButton(
        key: ValueKey('$name $verb'),
        iconSize: 30,
        constraints: const BoxConstraints(minWidth: 80, minHeight: 44),
        padding: EdgeInsets.zero,
        color: Palette.ink,
        onPressed: onChanged == null
            ? null
            : () {
                GameAudio.instance.play(Sfx.wheel);
                onChanged!((digit + change) % 10);
              },
        icon: Icon(icon),
      ),
    ),
  );
}

/// Calls a unit to help. It disappears once used.
class _UnitButton extends StatelessWidget {
  const _UnitButton({required this.unit, required this.onTap});

  final Unit unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: unit.power,
    child: SizedBox(
      width: 72,
      child: GameButton(
        onTap: onTap,
        color: const Color(0xFFE9D8AE),
        sound: null,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Icon(
                switch (unit) {
                  Unit.archer => Icons.near_me_rounded,
                  Unit.shieldBearer => Icons.add_moderator_rounded,
                  Unit.rider => Icons.bolt_rounded,
                  Unit.healer => Icons.healing_rounded,
                  Unit.engineer => Icons.build_rounded,
                },
                size: 23,
                color: const Color(0xFF9A4B12),
              ),
              Text(
                unit.label,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Shout extends StatelessWidget {
  const _Shout(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w800,
        color: Palette.lamp,
        shadows: [
          Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 3)),
          Shadow(color: Color(0xAA000000), blurRadius: 18),
        ],
      ),
    ),
  );
}
