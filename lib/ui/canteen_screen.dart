import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/sharing.dart';
import '../data/progress_store.dart';
import '../domain/farm.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'read_aloud.dart';
import 'room.dart';
import 'sprites.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// Inside the canteen. A meal means sharing bread between two tables, by a
/// rule that has to be worked out.
class CanteenScreen extends StatefulWidget {
  const CanteenScreen({required this.store, this.random, super.key});

  final ProgressStore store;
  final Random? random;

  @override
  State<CanteenScreen> createState() => _CanteenScreenState();
}

class _CanteenScreenState extends State<CanteenScreen>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );
  late final _random = widget.random ?? Random();
  late Sharing _meal = sharingFor(_progress.grade!, _random);
  var _blue = 0;
  var _orange = 0;
  var _misses = 0;

  /// Villagers who joined after the meal.
  int? _joined;

  Progress get _progress => widget.store.value;
  int get _left => _meal.total - _blue - _orange;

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

  void _move({required bool blue, required int by}) {
    final now = blue ? _blue : _orange;
    final step = by > 0 ? min(by, _left) : max(by, -now);
    if (step == 0) return;
    GameAudio.instance.play(Sfx.plant);
    setState(() => blue ? _blue += step : _orange += step);
  }

  void _try() {
    if (_blue == _meal.first) return _serve(right: _misses == 0);
    GameAudio.instance.play(Sfx.wrong);
    setState(() => _misses++);
  }

  void _serve({required bool right}) {
    final before = _progress.army;
    widget.store.update((now) => now.serve(right: right));
    GameAudio.instance.play(Sfx.victory);
    setState(() {
      _blue = _meal.first;
      _orange = _meal.total - _meal.first;
      _joined = _progress.army - before;
    });
  }

  void _again() => setState(() {
    _meal = sharingFor(_progress.grade!, _random);
    _blue = _orange = _misses = 0;
    _joined = null;
  });

  @override
  Widget build(BuildContext context) {
    final can = _joined != null || _progress.canServe;
    return Room(
      building: Building.canteen,
      align: .9,
      advice: _joined != null
          ? 'Afiyet olsun! $_joined köylü doydu ve ordumuza katıldı.'
          : !can
          ? 'Bir sofra ${Building.mealFood} yiyecek ister. Sende '
                '${_progress.farm.food} var. Tarladan biraz daha toplayalım!'
          : _misses == 1
          ? '${_meal.hint} Bir hakkın daha var!'
          : _misses > 1
          ? 'Birlikte bakalım: ${_meal.solution}'
          : null,
      bottom: _bottom(can),
      children: (space) => [
        if (_joined != null)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _clock,
              builder: (_, _) => CustomPaint(
                size: space.screen,
                painter: _Guests(_clock.value * 60, space),
              ),
            ),
          ),
        if (can) ...[
          _table(space, blue: true),
          _table(space, blue: false),
          if (_joined == null && _misses == 0) _task(space),
        ],
      ],
    );
  }

  Widget _task(RoomSpace space) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(70, 8, 12, 0),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 580,
          maxHeight: space.screen.height * .36,
        ),
        child: Parchment(
          child: SingleChildScrollView(
            child: ReadAloud(
              _meal.text,
              child: Text(
                _meal.text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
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

  Widget _table(RoomSpace space, {required bool blue}) {
    final count = blue ? _blue : _orange;
    final name = blue ? 'Mavi masa' : 'Turuncu masa';
    final cloth = space.box(blue ? .19 : .81, .645, .60, .24);
    final open = _joined == null && _misses < 2;
    return Positioned.fromRect(
      rect: cloth,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              label: '$name, $count ekmek',
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 206,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        for (var i = 0; i < count; i++)
                          const SizedBox.square(
                            dimension: 34,
                            child: GoodPicture(Good.bread),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (open)
            FittedBox(
              child: Row(
                children: [
                  for (final by in [-1, 1, 5])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Tappable(
                        label: by < 0
                            ? '$name: 1 ekmek geri al'
                            : '$name: $by ekmek koy',
                        onTap: () => _move(blue: blue, by: by),
                        child: Container(
                          width: 50,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: by < 0
                                ? const Color(0xF20D242B)
                                : blue
                                ? const Color(0xFF3F8FD2)
                                : const Color(0xFFE8873A),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Text(
                            by < 0 ? '−1' : '+$by',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: by < 0 ? Palette.paper : Palette.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _bottom(bool can) {
    if (_joined != null || !can) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_joined != null && _progress.canServe) ...[
            SizedBox(
              width: 200,
              child: GameButton.text('Bir sofra daha', onTap: _again),
            ),
            const SizedBox(width: 10),
          ],
          SizedBox(
            width: 200,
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
        width: 240,
        child: GameButton.text(
          'Anladım, sofrayı kur',
          sound: null,
          onTap: () => _serve(right: false),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Semantics(
          label: 'Sepette $_left ekmek kaldı',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 3, 12, 3),
            decoration: BoxDecoration(
              color: const Color(0xE00D242B),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0x66FFC145), width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(
                  dimension: 34,
                  child: GoodPicture(Good.bread),
                ),
                const SizedBox(width: 6),
                Text(
                  'Kalan: $_left',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Palette.lamp,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 180,
          child: GameButton.text(
            'Sofrayı kur',
            sound: null,
            onTap: _left == 0 ? _try : null,
          ),
        ),
      ],
    );
  }
}

/// Villagers who are glad about the meal.
class _Guests extends CustomPainter {
  _Guests(this.seconds, this.space);

  final double seconds;
  final RoomSpace space;

  @override
  void paint(Canvas canvas, Size size) {
    final batch = SpriteBatch(SpriteSheet.soldiers);
    for (final (i, x) in const [.36, .43, .57, .64].indexed) {
      batch.soldier(
        i % SpriteBatch.soldierTypes,
        Move.cheer,
        seconds + i * .3,
        space.at(x, .84),
        space.size.height * .27,
      );
    }
    batch.draw(canvas);
  }

  @override
  bool shouldRepaint(_Guests old) => true;
}
