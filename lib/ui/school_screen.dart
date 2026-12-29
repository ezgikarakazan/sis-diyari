import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/lessons.dart';
import '../data/progress_store.dart';
import '../domain/question.dart';
import 'game_widgets.dart';
import 'read_aloud.dart';
import 'sprites.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// The school: the player is the teacher. A child shows an answer, and the
/// player checks it, puts it right and finds the explanation that helps.
class SchoolScreen extends StatefulWidget {
  const SchoolScreen({required this.store, this.random, super.key});

  final ProgressStore store;
  final Random? random;

  @override
  State<SchoolScreen> createState() => _SchoolScreenState();
}

enum _Step { check, correct, explain, understood }

class _SchoolScreenState extends State<SchoolScreen>
    with SingleTickerProviderStateMixin {
  static const _levels = [Difficulty.easy, Difficulty.medium, Difficulty.hard];
  static const _names = ['Elif', 'Kerem', 'Zeynep', 'Arda', 'Defne', 'Mert'];
  static const _fine = 'Doğru yapmışsın!';
  static const _mistake = 'Burada bir yanlış var';

  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );
  late final _random = widget.random ?? Random();
  late final _topics = topicsToTeach(widget.store.value, _random);
  late final _children = ([..._names]..shuffle(_random)).take(3).toList();

  /// The child who is being helped.
  int? _child;
  late Lesson _lesson;
  var _step = _Step.check;
  var _turn = 0;

  /// Choices that did not help in this step.
  final _tried = <String>{};
  var _slipped = false;
  var _clean = 0;
  var _done = false;
  int _earned = 0;

  String get _name => _children[_child!];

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
    super.dispose();
  }

  void _start(int child) {
    GameAudio.instance
      ..play(Sfx.tap)
      ..music(Music.question);
    setState(() {
      _child = child;
      _open();
    });
  }

  void _open() {
    _lesson = lessonOn(_topics[_child!], _levels[_turn], _random);
    _step = _Step.check;
    _tried.clear();
    _slipped = false;
  }

  String get _wanted => switch (_step) {
    _Step.check => _lesson.claimRight ? _fine : _mistake,
    _Step.correct => _lesson.question.answer,
    _ => _lesson.question.hint,
  };

  void _choose(String choice) {
    if (choice != _wanted) {
      GameAudio.instance.play(Sfx.wrong);
      setState(() {
        _tried.add(choice);
        _slipped = true;
      });
      return;
    }
    final next = switch (_step) {
      _Step.check when !_lesson.claimRight => _Step.correct,
      _Step.check || _Step.correct => _Step.explain,
      _ => _Step.understood,
    };
    GameAudio.instance.play(
      next == _Step.understood ? Sfx.victory : Sfx.correct,
    );
    setState(() {
      _step = next;
      _tried.clear();
      if (next == _Step.understood && !_slipped) _clean++;
    });
  }

  void _next() => setState(() {
    if (_turn + 1 < _levels.length) {
      _turn++;
      _open();
      return;
    }
    _done = true;
    final before = widget.store.value.gold;
    widget.store.update((now) => now.finishLesson(_clean));
    _earned = widget.store.value.gold - before;
    GameAudio.instance
      ..music(Music.camp)
      ..play(Sfx.coins);
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFE8CFA0),
    body: Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _clock,
          builder: (_, _) => CustomPaint(
            painter: _Classroom(
              _clock.value * 60,
              child: _child,
              happy: _done || _child != null && _step == _Step.understood,
            ),
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      tooltip: 'Köye dön',
                      onPressed: () => Navigator.of(context).pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xD90D242B),
                        foregroundColor: Palette.paper,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Center(
                        heightFactor: 1,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 620),
                          child: _Blackboard(child: _board()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    CountChip(
                      Icons.sentiment_very_satisfied_rounded,
                      _clean,
                      'soruyu ilk seferde anlattın',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 860,
                  maxHeight: MediaQuery.sizeOf(context).height * .56,
                ),
                child: SingleChildScrollView(child: _bottom()),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _board() {
    if (_done) {
      return _chalk(
        'Ders bitti!',
        '$_name konuyu anladı. $_earned altın kazandın. En iyi öğrenme yolu, '
            'anlatmaktır!',
      );
    }
    if (_child == null) {
      return _chalk(
        'Bugün öğretmen sensin!',
        'Köyün çocukları takıldıkları konularda senden yardım istiyor. Kime '
            'anlatalım?',
      );
    }
    final question = _lesson.question;
    return ReadAloud(
      '${question.scene} ${question.prompt} $_name diyor ki: Bence cevap '
      '${_lesson.claim}.',
      child: _chalk(question.prompt, question.scene, titleLast: true),
    );
  }

  Widget _chalk(String title, String text, {bool titleLast = false}) {
    final parts = [
      Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 21,
          height: 1.2,
          fontWeight: FontWeight.w800,
          color: Color(0xFFFFF3C9),
        ),
      ),
      Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16.5,
          height: 1.25,
          color: Colors.white,
        ),
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: titleLast ? parts.reversed.toList() : parts,
    );
  }

  Widget _bottom() {
    if (_done) {
      return SizedBox(
        width: 260,
        child: GameButton.text(
          'Köye dön',
          onTap: () => Navigator.of(context).pop(true),
        ),
      );
    }
    if (_child == null) {
      return Row(
        children: [
          for (final (i, topic) in _topics.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: GameButton(
                onTap: () => _start(i),
                color: const Color(0xFFE9D8AE),
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    Text(
                      _children[i],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      topic.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, height: 1.2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    }
    if (_step == _Step.understood) {
      return Row(
        children: [
          Expanded(
            child: _says(
              'Aaa, şimdi anladım! ${_lesson.question.solution} '
              'Teşekkürler öğretmenim!',
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 170,
            child: GameButton.text(
              _turn + 1 < _levels.length ? 'Sıradaki soru' : 'Dersi bitir',
              onTap: _next,
            ),
          ),
        ],
      );
    }
    final choices = switch (_step) {
      _Step.check => const [_fine, _mistake],
      _Step.correct => _lesson.others,
      _ => _lesson.tips,
    };
    final long = _step == _Step.explain || choices.any((c) => c.length > 24);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _says(
          _tried.isEmpty
              ? switch (_step) {
                  _Step.check => 'Bence cevap “${_lesson.claim}”. Sence?',
                  _Step.correct => 'Öyle mi? Doğrusu hangisi öğretmenim?',
                  _ => 'Peki bunu nasıl düşünmeliyim? Bana anlatır mısın?',
                }
              : switch (_step) {
                  _Step.check => 'Emin misin? Soruyu bir de birlikte çözelim.',
                  _Step.correct =>
                    'Bu da olmadı galiba. ${_lesson.question.hint}',
                  _ => 'Bu ipucu başka bir konuyu anlatıyor sanki…',
                },
        ),
        const SizedBox(height: 8),
        if (long)
          for (final choice in choices)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _choice(choice, small: true),
            )
        else
          Row(
            children: [
              for (final (i, choice) in choices.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: _choice(choice)),
              ],
            ],
          ),
      ],
    );
  }

  Widget _choice(String text, {bool small = false}) => GameButton(
    onTap: _tried.contains(text) ? null : () => _choose(text),
    color: const Color(0xFF2F7F86),
    ink: Colors.white,
    sound: null,
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: small ? 7 : 11),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: small ? 16 : 19,
        height: 1.2,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  /// What the child says.
  Widget _says(String text) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Palette.paper,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomRight: Radius.circular(18),
          bottomLeft: Radius.circular(3),
        ),
        boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 8)],
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$_name: ',
              style: const TextStyle(color: Color(0xFF9A4B12)),
            ),
            TextSpan(text: text),
          ],
        ),
        style: const TextStyle(
          fontSize: 17,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: Palette.ink,
        ),
      ),
    ),
  );
}

/// A green board in a wooden frame.
class _Blackboard extends StatelessWidget {
  const _Blackboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2B6A57), Color(0xFF1D4A3E)],
      ),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF8A5A2B), width: 7),
      boxShadow: const [
        BoxShadow(
          color: Color(0x66000000),
          blurRadius: 12,
          offset: Offset(0, 5),
        ),
      ],
    ),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    child: SingleChildScrollView(child: child),
  );
}

/// A sunny classroom with the children in it.
class _Classroom extends CustomPainter {
  _Classroom(this.seconds, {required this.child, required this.happy});

  final double seconds;

  /// The one at the front, or null while everyone waits.
  final int? child;
  final bool happy;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final wall = Rect.fromLTRB(0, 0, w, h * .66);
    canvas.drawRect(
      wall,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7E3B8), Color(0xFFE9C98D)],
        ).createShader(wall),
    );
    // Windows on both sides, with the hills outside.
    for (final x in [.03, .84]) {
      final pane = Rect.fromLTWH(w * x, h * .20, w * .13, h * .32);
      final sky = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9FD8F2), Color(0xFFDDF3F0)],
        ).createShader(pane);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(pane.inflate(7), const Radius.circular(10)),
          Paint()..color = const Color(0xFF9C6A36),
        )
        ..drawRect(pane, sky)
        ..save()
        ..clipRect(pane)
        ..drawCircle(
          pane.bottomLeft + Offset(pane.width * .2, pane.height * .35),
          pane.width * .75,
          Paint()..color = const Color(0xFF8DBB5A),
        )
        ..drawCircle(
          pane.bottomRight + Offset(0, pane.height * .45),
          pane.width * .8,
          Paint()..color = const Color(0xFF6FA548),
        )
        ..restore();
      final bar = Paint()
        ..color = const Color(0xFF9C6A36)
        ..strokeWidth = 5;
      canvas
        ..drawLine(pane.topCenter, pane.bottomCenter, bar)
        ..drawLine(pane.centerLeft, pane.centerRight, bar);
    }
    // Wooden floor.
    final floor = Rect.fromLTRB(0, h * .66, w, h);
    canvas
      ..drawRect(
        floor,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFB8803F), Color(0xFF8E5C2A)],
          ).createShader(floor),
      )
      ..drawRect(
        Rect.fromLTRB(0, h * .645, w, h * .668),
        Paint()..color = const Color(0xFF7E5226),
      );
    final gap = Paint()
      ..color = const Color(0x40512F10)
      ..strokeWidth = 2;
    for (var i = -8; i <= 8; i++) {
      canvas.drawLine(
        Offset(w * (.5 + i * .07), floor.top),
        Offset(w * (.5 + i * .16), h),
        gap,
      );
    }
    final batch = SpriteBatch(SpriteSheet.soldiers);
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: .25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    void pupil(int i, double x, double y, double scale) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * x, h * y),
          width: h * scale * .30,
          height: h * scale * .08,
        ),
        shadow,
      );
      batch.soldier(
        i % SpriteBatch.soldierTypes,
        happy ? Move.cheer : Move.idle,
        seconds + i * .4,
        Offset(w * x, h * y),
        h * scale,
      );
    }

    if (child case final child?) {
      pupil(child, .5, .73, .48);
    } else {
      for (var i = 0; i < 3; i++) {
        pupil(i, .19 + i * .31, .72, .40);
      }
    }
    batch.draw(canvas);
  }

  @override
  bool shouldRepaint(_Classroom old) => true;
}
