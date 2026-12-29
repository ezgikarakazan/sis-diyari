import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/bakery.dart';
import '../data/progress_store.dart';
import '../domain/farm.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'read_aloud.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// The bakery: the player reads a recipe and fills a jar with the right amount
/// of flour, cup by cup. Then the bread goes into the oven.
class BakeryScreen extends StatefulWidget {
  const BakeryScreen({required this.store, this.random, super.key});

  final ProgressStore store;
  final Random? random;

  @override
  State<BakeryScreen> createState() => _BakeryScreenState();
}

class _BakeryScreenState extends State<BakeryScreen> {
  late final _random = widget.random ?? Random();
  late Recipe _recipe;

  /// The cups in the jar, in parts of a full cup.
  final _poured = <int>[];
  var _misses = 0;

  /// Loaves that just came out of the oven.
  int? _baked;

  Progress get _progress => widget.store.value;
  int get _sum => _poured.fold(0, (a, b) => a + b);

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _recipe = recipeFor(_progress.grade!, _random);
    _poured.clear();
    _misses = 0;
    _baked = null;
  }

  void _pour(int cup) {
    if (_sum + cup > Recipe.jarCups * _recipe.parts) return;
    GameAudio.instance.play(Sfx.plant);
    setState(() => _poured.add(cup));
  }

  void _back() {
    GameAudio.instance.play(Sfx.tap);
    setState(_poured.removeLast);
  }

  void _try() {
    if (_sum == _recipe.amount) return _bake(right: _misses == 0);
    GameAudio.instance.play(Sfx.wrong);
    setState(() => _misses++);
  }

  void _bake({required bool right}) {
    final loaves = _progress.loaves(right: right);
    widget.store.update((now) => now.bake(right: right));
    GameAudio.instance.play(right ? Sfx.victory : Sfx.coins);
    setState(() => _baked = loaves);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/village.webp',
          fit: BoxFit.cover,
          alignment: const Alignment(0, .5),
          excludeFromSemantics: true,
        ),
        LayoutBuilder(
          builder: (_, box) => Stack(
            children: [
              Positioned(
                left: box.maxWidth * .70,
                top: box.maxHeight * .16,
                width: box.maxHeight * .60,
                height: box.maxHeight * .60,
                child: BuildingPicture(
                  Building.bakery,
                  level: _progress.level(Building.bakery),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Column(
            children: [
              _top(),
              Expanded(child: _middle()),
              const SizedBox(height: 6),
              _bottom(),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _top() => Row(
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
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.sizeOf(context).height * .36,
            ),
            child: Parchment(
              child: SingleChildScrollView(
                child: ReadAloud(
                  '${_recipe.text} Gereken unu kavanoza doldur!',
                  child: _ask(),
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _stock(Good.wheat),
          const SizedBox(height: 4),
          _stock(Good.bread),
        ],
      ),
    ],
  );

  Widget _stock(Good good) => Semantics(
    label: '${_progress.farm.goodsOf(good)} ${good.label.toLowerCase()}',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.fromLTRB(6, 2, 10, 2),
      decoration: BoxDecoration(
        color: const Color(0xD90D242B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x66FFC145), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(dimension: 28, child: GoodPicture(good)),
          const SizedBox(width: 4),
          Text(
            '${_progress.farm.goodsOf(good)}',
            textScaler: TextScaler.noScaling,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Palette.lamp,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _ask() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _recipe.text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 17,
          height: 1.25,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 2),
      const Text(
        'Gereken unu kavanoza doldur!',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 22,
          height: 1.15,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );

  Widget _middle() {
    if (_baked case final baked?) return Center(child: _bread(baked));
    final still = MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Semantics(
            label:
                'Kavanozda ${Recipe.write(_sum, _recipe.parts)} bardak un var',
            child: AspectRatio(
              aspectRatio: .86,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: _sum / (Recipe.jarCups * _recipe.parts)),
                duration: Duration(milliseconds: still ? 0 : 380),
                curve: Curves.easeOutBack,
                builder: (_, level, _) =>
                    CustomPaint(painter: _JarPainter(level)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(width: 150, child: _written()),
        ],
      ),
    );
  }

  /// What is in the jar, written as a sum. The player adds it up.
  Widget _written() => _poured.isEmpty
      ? const SizedBox()
      : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xE00D242B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  reverse: true,
                  child: Text(
                    [
                      for (final cup in _poured)
                        Recipe.write(cup, _recipe.parts),
                    ].join(' + '),
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.3,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            if (_misses < 2)
              IconButton(
                tooltip: 'Son bardağı geri al',
                onPressed: _back,
                style: IconButton.styleFrom(
                  backgroundColor: Palette.paper,
                  foregroundColor: Palette.ink,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.undo_rounded),
              ),
          ],
        );

  Widget _bread(int loaves) => TweenAnimationBuilder<double>(
    tween: Tween(
      begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0,
      end: 1,
    ),
    duration: const Duration(milliseconds: 900),
    curve: Curves.elasticOut,
    builder: (_, t, child) => Transform.scale(scale: max(0, t), child: child),
    child: FittedBox(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            for (var i = 0; i < loaves; i++)
              const SizedBox.square(
                dimension: 96,
                child: GoodPicture(Good.bread),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _bottom() {
    if (_baked != null || _misses >= 2) {
      final right = _baked != null && _misses == 0;
      final more = _baked != null && _progress.canBake;
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 130),
        child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: CrowSays(
                  _baked == null
                      ? 'Birlikte bakalım: ${_recipe.solution}'
                      : right
                      ? 'Mis gibi koktu! Unu tam ölçtün, $_baked ekmek çıktı.'
                      : '$_baked ekmek pişti. Unu ilk seferde tam ölçersek bir '
                            'tane daha çıkar.',
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 190,
              child: _baked == null
                  ? GameButton.text(
                      'Anladım, pişir',
                      sound: null,
                      onTap: () => _bake(right: false),
                    )
                  : more
                  ? GameButton.text('Yeni tepsi', onTap: () => setState(_next))
                  : GameButton.text(
                      'Köye dön',
                      onTap: () => Navigator.of(context).pop(),
                    ),
            ),
          ],
        ),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_misses == 1) ...[
            CrowSays('${_recipe.hint} Bir hakkın daha var!'),
            const SizedBox(height: 6),
          ],
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFA9713A), Color(0xFF7A4B22)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF4F2F14),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      for (final (i, cup) in _recipe.cups.indexed)
                        Expanded(child: _cup(i, cup)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 150,
                child: GameButton.text(
                  'Pişir',
                  sound: null,
                  onTap: _poured.isEmpty ? null : _try,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cup(int i, int cup) {
    final name = Recipe.write(cup, _recipe.parts);
    return Tappable(
      label: '$name bardak un ekle',
      onTap: () => _pour(cup),
      child: SizedBox(
        height: 78,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            SizedBox.square(
              dimension: 76 - i * 7,
              child: Image.asset(
                'assets/images/scoop.webp',
                excludeFromSemantics: true,
              ),
            ),
            SignTag(name, bright: true),
          ],
        ),
      ),
    );
  }
}

/// A glass jar with a line for every full cup.
class _JarPainter extends CustomPainter {
  _JarPainter(this.level);

  /// How full it is, from 0 to 1.
  final double level;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final glass = RRect.fromLTRBAndCorners(
      w * .06,
      h * .07,
      w * .94,
      h * .98,
      topLeft: Radius.circular(w * .08),
      topRight: Radius.circular(w * .08),
      bottomLeft: Radius.circular(w * .16),
      bottomRight: Radius.circular(w * .16),
    );
    // The scale uses the straight part of the jar.
    final bottom = glass.bottom;
    final reach = glass.height * .92;
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(w / 2, h * .98),
          width: w * .95,
          height: h * .09,
        ),
        Paint()
          ..color = const Color(0x59000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawRRect(glass, Paint()..color = const Color(0x8CDDF3F5))
      ..save()
      ..clipRRect(glass);
    final top = bottom - reach * level.clamp(0, 1.05);
    if (level > .001) {
      final flour = Rect.fromLTRB(glass.left, top, glass.right, bottom);
      canvas
        ..drawRect(
          flour,
          Paint()
            ..shader = const LinearGradient(
              colors: [
                Color(0xFFD9C9A6),
                Color(0xFFFFF9EA),
                Color(0xFFFFFDF6),
                Color(0xFFDCCBA8),
              ],
              stops: [0, .3, .65, 1],
            ).createShader(flour),
        )
        ..drawOval(
          Rect.fromCenter(
            center: Offset(w / 2, top),
            width: glass.width,
            height: h * .05,
          ),
          Paint()..color = const Color(0xFFFFFFFF),
        );
    }
    canvas.restore();
    final line = Paint()
      ..color = const Color(0xFF1E5560)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i <= Recipe.jarCups; i++) {
      final y = bottom - reach * i / Recipe.jarCups;
      canvas.drawLine(
        Offset(glass.left + 3, y),
        Offset(glass.left + w * .24, y),
        line,
      );
      TextPainter(
          text: TextSpan(
            text: '$i',
            style: TextStyle(
              fontFamily: 'Baloo2',
              fontSize: h * .11,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1E5560),
            ),
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, Offset(glass.left + w * .28, y - h * .075));
    }
    canvas
      // Light on the glass, its edge and the rim.
      ..drawRRect(
        RRect.fromLTRBR(
          w * .80,
          h * .18,
          w * .86,
          h * .80,
          Radius.circular(w * .03),
        ),
        Paint()..color = const Color(0x99FFFFFF),
      )
      ..drawRRect(
        glass,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFFF2FCFD),
      )
      ..drawRRect(
        RRect.fromLTRBR(
          w * .02,
          h * .02,
          w * .98,
          h * .10,
          Radius.circular(h * .04),
        ),
        Paint()..color = const Color(0xFFB9783C),
      );
  }

  @override
  bool shouldRepaint(_JarPainter old) => old.level != level;
}
