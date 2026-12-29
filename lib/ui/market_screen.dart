import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/market.dart';
import '../data/progress_store.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'sprites.dart';
import 'read_aloud.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// The market: customers buy what the village made, and the player counts out
/// their change in coins.
class MarketScreen extends StatefulWidget {
  const MarketScreen({required this.store, this.random, super.key});

  final ProgressStore store;
  final Random? random;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen>
    with SingleTickerProviderStateMixin {
  static const _coins = [1, 5, 10, 20, 50];

  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );
  late final _random = widget.random ?? Random();
  Order? _order;
  final _given = <int>[];
  var _customer = 0;
  var _misses = 0;

  /// The sale is done; the next customer waits.
  var _sold = false;

  Progress get _progress => widget.store.value;
  int get _sum => _given.fold(0, (a, b) => a + b);

  @override
  void initState() {
    super.initState();
    _greet();
  }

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

  void _greet() {
    _order = orderFrom(_progress.farm.goods, _progress.grade!, _random);
    _given.clear();
    _misses = 0;
    _sold = false;
    _customer++;
  }

  void _add(int coin) {
    if (_given.length >= 14) return;
    GameAudio.instance.play(Sfx.coins);
    setState(() => _given.add(coin));
  }

  void _take(int index) {
    GameAudio.instance.play(Sfx.tap);
    setState(() => _given.removeAt(index));
  }

  void _hand() {
    final order = _order!;
    if (_sum == order.change) return _sell(right: _misses == 0);
    GameAudio.instance.play(Sfx.wrong);
    setState(() => _misses++);
  }

  void _sell({required bool right}) {
    final order = _order!;
    widget.store.update(
      (now) => now.sell(order.goods, order.price, right: right),
    );
    GameAudio.instance.play(right ? Sfx.victory : Sfx.coins);
    setState(() => _sold = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/pasture.webp',
          fit: BoxFit.cover,
          alignment: const Alignment(0, .5),
          excludeFromSemantics: true,
        ),
        AnimatedBuilder(
          animation: _clock,
          builder: (_, _) => CustomPaint(
            painter: _Customer(
              _clock.value * 60,
              _customer,
              pleased: _sold,
              present: _order != null,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (_, box) => Stack(
            children: [
              Positioned(
                left: box.maxWidth * .70,
                top: box.maxHeight * .20,
                width: box.maxHeight * .52,
                height: box.maxHeight * .52,
                child: BuildingPicture(
                  Building.market,
                  level: _progress.level(Building.market),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Column(
            children: [
              Expanded(child: _top()),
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
        tooltip: 'Çiftliğe dön',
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
            constraints: const BoxConstraints(maxWidth: 560),
            child: _order == null
                ? const CrowSays(
                    'Tezgâhımız boş. Tarladan ve hayvanlardan ürün toplayınca '
                    'yine gelelim!',
                  )
                : Parchment(
                    child: SingleChildScrollView(
                      child: ReadAloud(
                        '${_order!.text} Para üstü kaç altın?',
                        child: _ask(),
                      ),
                    ),
                  ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      CountChip(Icons.paid_rounded, _progress.gold, 'altın'),
    ],
  );

  Widget _ask() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _order!.text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 17,
          height: 1.25,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 2),
      const Text(
        'Para üstü kaç altın?',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 22,
          height: 1.15,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );

  Widget _bottom() {
    final order = _order;
    if (order == null) {
      return SizedBox(
        width: 240,
        child: GameButton.text(
          'Çiftliğe dön',
          onTap: () => Navigator.of(context).pop(),
        ),
      );
    }
    if (_sold || _misses >= 2) {
      final tip = _sold && _misses == 0;
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 130),
        child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: CrowSays(
                  !_sold
                      ? 'Birlikte bakalım: ${order.solution}'
                      : tip
                      ? 'Doğru! ${order.price} altın kazandın, müşteri '
                            '${_progress.perk(Building.market)} altın da bahşiş verdi.'
                      : 'Satış tamam, ${order.price} altın kazandın.',
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 190,
              child: _sold
                  ? GameButton.text('Sıradaki', onTap: () => setState(_greet))
                  : GameButton.text(
                      'Anladım',
                      onTap: () => _sell(right: false),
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
            CrowSays('${order.hint} Bir hakkın daha var!'),
            const SizedBox(height: 6),
          ],
          _counter(),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final coin in _coins)
                Expanded(
                  child: Center(
                    child: Tappable(
                      label: '$coin altın ekle',
                      onTap: () => _add(coin),
                      child: Coin(coin),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              SizedBox(
                width: 150,
                child: GameButton.text(
                  'Ver',
                  sound: null,
                  onTap: _given.isEmpty ? null : _hand,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The coins on the counter. A tap takes one back.
  Widget _counter() => Container(
    height: 54,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFA9713A), Color(0xFF7A4B22)],
      ),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF4F2F14), width: 2),
    ),
    child: Row(
      children: [
        Expanded(
          child: _given.isEmpty
              ? const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Altınlara dokun, para üstünü buraya say.',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (i, coin) in _given.indexed)
                        Tappable(
                          label: '$coin altını geri al',
                          onTap: () => _take(i),
                          child: Coin(coin, size: 44, tap: 48),
                        ),
                    ],
                  ),
                ),
        ),
        const SizedBox(width: 10),
        Text(
          '$_sum altın',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

/// A gold coin with its value.
class Coin extends StatelessWidget {
  const Coin(this.value, {this.size = 56, this.tap = 58, super.key});

  final int value;
  final double size;

  /// The room it takes, never smaller than a fingertip.
  final double tap;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tap,
    child: Center(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(-.35, -.45),
            colors: [Color(0xFFFFF1B8), Color(0xFFFFC94D), Color(0xFFD98E15)],
            stops: [0, .5, 1],
          ),
          border: Border.all(color: const Color(0xFF9A5E08), width: 2.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 4,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          '$value',
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: size * .42,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF5A3300),
          ),
        ),
      ),
    ),
  );
}

class _Customer extends CustomPainter {
  _Customer(
    this.seconds,
    this.turn, {
    required this.pleased,
    required this.present,
  });

  final double seconds;
  final int turn;
  final bool pleased;
  final bool present;

  @override
  void paint(Canvas canvas, Size size) {
    if (!present) return;
    final h = size.height;
    final foot = Offset(size.width * .16, h * .66);
    canvas.drawOval(
      Rect.fromCenter(center: foot, width: h * .16, height: h * .04),
      Paint()
        ..color = Colors.black.withValues(alpha: .25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    SpriteBatch(SpriteSheet.soldiers)
      ..soldier(
        turn % SpriteBatch.soldierTypes,
        pleased ? Move.cheer : Move.idle,
        seconds,
        foot,
        h * .55,
      )
      ..draw(canvas);
  }

  @override
  bool shouldRepaint(_Customer old) => true;
}
