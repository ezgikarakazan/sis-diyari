import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../domain/battle.dart';
import '../domain/question.dart';
import 'arrange_board.dart';
import 'battlefield.dart';
import 'game_widgets.dart';
import 'theme.dart';
import 'world.dart';

/// The face-off where a question is asked: commander on one side, fog on the other.
class DuelView extends StatefulWidget {
  const DuelView({
    required this.battle,
    required this.onWon,
    required this.onContinue,
    this.onAnswered,
    super.key,
  });

  final Battle battle;

  /// Called when the celebration of a correct answer ends.
  final VoidCallback onWon;

  /// Called once the solution has been read.
  final VoidCallback onContinue;

  /// Called right after every answer.
  final ValueChanged<AnswerResult>? onAnswered;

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
    duration: const Duration(milliseconds: 5000),
  );
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  late final Question _question = widget.battle.question!;
  late final bool _gate = widget.battle.atGate;
  late final int _army = widget.battle.army;
  late final int _foggies = _gate
      ? 26
      : 6 + 6 * (widget.battle.difficulty?.steps ?? 1);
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
    _enter.dispose();
    _charge.dispose();
    _shake.dispose();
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
  }

  Future<void> _answer(String choice) async {
    if (_waiting != null || _correct || _failed) return;
    setState(() => _waiting = choice);
    GameAudio.instance.play(Sfx.select);
    if (!_still) {
      await Future<void>.delayed(const Duration(milliseconds: 850));
      if (!mounted) return;
    }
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
      if (!_still) {
        await Future<void>.delayed(const Duration(milliseconds: 550));
        if (!mounted) return;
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

  double _part(double begin, double end, [Curve curve = Curves.easeOutBack]) =>
      Interval(begin, end, curve: curve).transform(_enter.value);

  /// Players who do not want to watch the charge can tap past it.
  void _skip() {
    if (_charge.isAnimating && _charge.value > .12) _charge.value = 1;
  }

  double get _seconds => _charge.value * BattlefieldPainter.chargeSeconds;

  @override
  Widget build(BuildContext context) => GestureDetector(
    // Only a shortcut, so screen readers need not hear about it.
    excludeFromSemantics: true,
    onTap: _skip,
    child: AnimatedBuilder(
      animation: Listenable.merge([_enter, _charge, _shake]),
      builder: (context, _) {
        final clash = (_seconds - BattlefieldPainter.clash).abs() < .5
            ? sin(_seconds * 60) * 3
            : 0.0;
        return Transform.translate(
          offset: Offset(
            sin(_shake.value * pi * 7) * 8 * (1 - _shake.value) + clash,
            clash * .6,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              LayoutBuilder(builder: (_, box) => _field(box.biggest)),
              _shout(),
              if (!_charge.isAnimating && _charge.value == 0)
                SafeArea(
                  minimum: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                  child: LayoutBuilder(
                    builder: (_, box) => _panels(box.biggest),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );

  Widget _field(Size size) {
    final arrive = _part(0, .7, Curves.easeOutCubic);
    final run = Curves.easeInOut.transform((_seconds / 2).clamp(0.0, 1.0));
    final camera = .22 + run * .30;
    final view = WorldFrame(size, camera: camera);
    final win = (_seconds - BattlefieldPainter.cheerFrom).clamp(0.0, 1.0);
    final shove = _failed || _battle.hintVisible
        ? .45 + sin(_shake.value * pi) * .55
        : 0.0;
    final hop = _seconds > .1 && _seconds < 1.9
        ? sin(_seconds * 13).abs() * .035
        : win > 0
        ? sin(_seconds * 8).abs() * .05
        : 0.0;
    final light = _light + win * .22;
    return World(
      light: light,
      fog: .7 * (1 - win * .6),
      camera: camera,
      crowd: (seconds) => BattlefieldPainter(
        seconds: seconds,
        army: _army,
        foggies: _foggies,
        light: light,
        charge: _seconds,
        shove: shove,
        enter: arrive,
        ground: .60 + run * .08,
      ),
      actors: [
        if (_gate)
          Placed(
            Actor.keeper,
            foot: view.at(.86 + (1 - arrive) * .3, .80 + run * .08),
            height: .66 * view.scale,
            opacity: 1 - win,
            flip: true,
          ),
        Placed(
          Actor.commander,
          foot: view.at(
            .37 - (1 - arrive) * .6 - shove * .03 + run * .14,
            .83 + run * .09 - hop,
          ),
          height: .47 * view.scale,
        ),
      ],
    );
  }

  Widget _shout() {
    final text = _seconds > BattlefieldPainter.cheerFrom
        ? 'Zafer!'
        : _seconds > 0 && _seconds < 1.5
        ? 'Hücum!'
        : _correct && _seconds == 0
        ? 'Doğru!'
        : _shake.isAnimating
        ? 'Az kaldı!'
        : null;
    return IgnorePointer(
      child: Align(
        alignment: Alignment(0, _seconds > 0 ? -.55 : -.08),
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
    final bar = narrow ? 50.0 : 0.0;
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

  Widget _ask() => Column(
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
            child: GameButton.text('Anladım', onTap: widget.onContinue),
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
    final answers = helpers.isEmpty || !idle
        ? board
        : Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: board),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, unit) in helpers.indexed) ...[
                    if (i > 0) const SizedBox(height: 6),
                    _UnitButton(unit: unit, onTap: () => _call(unit)),
                  ],
                ],
              ),
            ],
          );
    if (_question.arranged) {
      // The board needs the full width, so the hint goes above it.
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

  void _call(Unit unit) => setState(() {
    _battle.use(unit);
    GameAudio.instance.play(unit == Unit.archer ? Sfx.arrow : Sfx.shield);
  });

  /// Keeps the pieces in place when the layout around the board changes.
  final _board = GlobalKey();

  Widget _arrange() => ArrangeBoard(
    key: _board,
    question: _question,
    tried: _battle.wrongChoices,
    solved: _correct,
    onAnswer: _waiting != null || _correct ? null : _answer,
  );

  /// Words need more room than numbers do.
  late final bool _wordy = _question.choices.any((c) => c.length > 5);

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
      width: 122,
      child: GameButton(
        onTap: onTap,
        color: const Color(0xFFE9D8AE),
        sound: null,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              Icon(
                unit == Unit.archer
                    ? Icons.near_me_rounded
                    : Icons.add_moderator_rounded,
                size: 24,
                color: const Color(0xFF9A4B12),
              ),
              const SizedBox(width: 6),
              Text(
                unit.label,
                style: const TextStyle(
                  fontSize: 17,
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
