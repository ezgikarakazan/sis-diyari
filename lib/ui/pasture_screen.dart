import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/village_unlocks.dart';
import '../data/progress_store.dart';
import '../domain/companion.dart';
import '../domain/farm.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'market_screen.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// The farm next to the village: animals bought with gold, companions, and the
/// way to the market. Pops with the index of a castle to show on the land map.
class PastureScreen extends StatefulWidget {
  const PastureScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<PastureScreen> createState() => _PastureScreenState();
}

class _PastureScreenState extends State<PastureScreen>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );
  final _bursts = <Burst>[];
  Timer? _tick;
  Timer? _timerOver;
  Animal? _timed;
  String? _news;

  Progress get _progress => widget.store.value;
  Farm get _farm => _progress.farm;
  int get _seconds => widget.store.seconds();
  bool get _still => MediaQuery.disableAnimationsOf(context);
  double get _now => (_clock.lastElapsedDuration?.inMilliseconds ?? 0) / 1000;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still) {
      _tick ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (Animal.values.any((a) => _farm.pen(a).isBusy(_seconds - 1))) {
          setState(() {});
        }
      });
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _timerOver?.cancel();
    _clock.dispose();
    super.dispose();
  }

  void _change(Farm Function(Farm) step) =>
      widget.store.update((now) => now.copyWith(farm: step(now.farm)));

  void _burst(Offset at, Color color, {bool falls = false}) {
    if (_still) return;
    _bursts
      ..removeWhere((b) => _now - b.start > BurstPainter.life)
      ..add(Burst(at, _now, color, falls: falls));
  }

  /// Collects, feeds or refreshes, whichever fits.
  void _care(Animal animal, Offset at) {
    final now = _seconds;
    final pen = _farm.pen(animal);
    if (pen.count == 0) {
      unawaited(_offer(animal));
      return;
    }
    if (pen.isReady(now)) {
      widget.store.update((progress) => progress.collect(animal, now));
      GameAudio.instance.play(Sfx.region);
      setState(() {
        _burst(at, Palette.lamp);
        _news =
            '${pen.count} ${animal.product.label.toLowerCase()} topladık! '
            'Pazarda satabiliriz.';
      });
    } else if (pen.isBusy(now)) {
      if (_farm.canRefresh(animal, now)) {
        _change((farm) => farm.refresh(animal, now));
        GameAudio.instance.play(Sfx.water);
        _burst(at, const Color(0xFF6CC8F0), falls: true);
      }
      _timerOver?.cancel();
      _timerOver = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _timed = null);
      });
      setState(() => _timed = animal);
    } else if (_farm.canFeed(animal)) {
      _change((farm) => farm.feed(animal, now));
      GameAudio.instance.play(Sfx.plant);
      setState(() {
        _burst(at, const Color(0xFFE9C46A));
        _news =
            'Afiyet olsun! Beş dakika sonra '
            '${animal.product.label.toLowerCase()} hazır.';
      });
    } else {
      GameAudio.instance.play(Sfx.tap);
      setState(
        () => _news =
            '${animal.label} acıkmış. ${animal.feed.label} ister, onu '
            'tarlamızda yetiştirelim.',
      );
    }
  }

  Future<void> _offer(Animal animal) => _shop(
    title: animal.label,
    text:
        'Bir ${animal.feed.label.toLowerCase()} yer, beş dakikada '
        '${animal.product.label.toLowerCase()} verir. '
        'En çok ${Pen.limit} tane alabilirsin.',
    price: animal.price,
    possible: _progress.canBuy(animal),
    picture: _animal(animal, 0),
    onBuy: () {
      widget.store.update((now) => now.buy(animal));
      _news = '${animal.label} çiftliğimize katıldı!';
    },
  );

  Future<void> _meet(Companion companion) async {
    if (_progress.companions.contains(companion)) {
      GameAudio.instance.play(Sfx.select);
      widget.store.update((now) => now.copyWith(companion: companion));
      setState(() => _news = '${companion.label} artık yanında. Yola hazır!');
      return;
    }
    await _shop(
      title: '${companion.kind} ${companion.label}',
      text: 'Savaşta yanında yürür. ${companion.help}',
      price: companion.price,
      possible: _progress.canAdopt(companion),
      picture: Image.asset(
        'assets/images/${companion.name}.webp',
        excludeFromSemantics: true,
      ),
      onBuy: () {
        widget.store.update((now) => now.adopt(companion));
        _news = '${companion.label} artık yol arkadaşın!';
      },
    );
  }

  Future<void> _visitMarket() async {
    if (_progress.buildings.contains(Building.market)) {
      GameAudio.instance.play(Sfx.tap);
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => MarketScreen(store: widget.store)),
      );
      if (mounted) setState(() => _news = null);
      return;
    }
    final unlock = unlockOf(Building.market)!;
    final open = isOpen(_progress, Building.market);
    var map = false;
    await _shop(
      title: Building.market.label,
      text: open
          ? Building.market.purpose
          : '${Building.market.purpose} Açmak için diyar haritasında '
                '${unlock.castleFor(_progress).name} çevresinde '
                '${unlock.regions} bölge kurtaralım. Şu an: '
                '${min(unlock.regions, unlock.freed(_progress))}'
                '/${unlock.regions}',
      price: Building.market.price,
      possible: _progress.canBuild(Building.market),
      picture: Image.asset(
        'assets/images/market.webp',
        excludeFromSemantics: true,
      ),
      onMap: open ? null : () => map = true,
      onBuy: () {
        widget.store.update((now) => now.build(Building.market));
        _news = 'Pazar kuruldu! Dokun, ilk müşterimizi karşılayalım.';
      },
    );
    if (map && mounted) Navigator.of(context).pop(unlock.castle);
  }

  /// Offers something for gold.
  Future<void> _shop({
    required String title,
    required String text,
    required int price,
    required bool possible,
    required Widget picture,
    required VoidCallback onBuy,
    VoidCallback? onMap,
  }) async {
    GameAudio.instance.play(Sfx.tap);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: GamePanel(
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: AspectRatio(aspectRatio: 1, child: picture),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 6,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 25,
                                  height: 1.2,
                                  fontWeight: FontWeight.w800,
                                  color: Palette.lamp,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Kapat',
                              color: Palette.paper,
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        Text(
                          text,
                          style: const TextStyle(fontSize: 16.5, height: 1.3),
                        ),
                        const SizedBox(height: 10),
                        if (onMap != null)
                          GameButton.text(
                            'Haritada göster',
                            onTap: () {
                              onMap();
                              Navigator.of(context).pop();
                            },
                          )
                        else ...[
                          GameButton.text(
                            '$price altına al',
                            sound: null,
                            onTap: possible
                                ? () => Navigator.of(context).pop(true)
                                : null,
                          ),
                          if (_progress.gold < price) ...[
                            const SizedBox(height: 6),
                            Text(
                              '${price - _progress.gold} altın daha gerek.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 15),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || yes != true) return;
    GameAudio.instance
      ..play(Sfx.coins)
      ..play(Sfx.freed);
    setState(onBuy);
  }

  String get _advice {
    final now = _seconds;
    return Animal.values.any((a) => _farm.pen(a).isReady(now))
        ? 'Hayvanlarımızın hediyesi hazır! Dokun ve topla.'
        : Animal.values.any(_farm.canFeed)
        ? 'Hayvanlarımız acıktı. Dokun, yemlerini ver!'
        : Animal.values.any((a) => _farm.pen(a).count > 0)
        ? 'Hayvanlar keyifli. Su verirsek daha çabuk hazır olurlar.'
        : 'Burası çiftliğimiz. Altınla hayvan alıp besleyebiliriz!';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: LayoutBuilder(
      builder: (_, box) => AnimatedBuilder(
        animation: _clock,
        builder: (_, _) => _pasture(box.biggest),
      ),
    ),
  );

  static const _picture = Size(1742, 972);

  Widget _pasture(Size size) {
    final Size(width: w, height: h) = size;
    final tall = max(h, w * _picture.height / _picture.width);
    double y(double part) => part * tall - (tall - h) * .75;
    final pen = min(w * .235, h * .52);
    final penHeight = pen * 290 / 520;
    final house = min(h * .42, w * .20);
    final shelf = min(60.0, h * .18);
    final friend = min(h * .25, w * .12);
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/pasture.webp',
          fit: BoxFit.cover,
          alignment: const Alignment(0, .5),
          excludeFromSemantics: true,
        ),
        for (final animal in Animal.values)
          Positioned(
            left: w * (.03 + animal.index * .245),
            top: y(.635) - penHeight * 1.12,
            width: pen,
            height: penHeight * 1.25,
            child: _pen(
              animal,
              pen,
              penHeight,
              Offset(
                w * (.03 + animal.index * .245) + pen / 2,
                y(.635) - penHeight * .5,
              ),
            ),
          ),
        Positioned(
          left: w * .885 - house / 2,
          top: y(.645) - house * .92,
          width: house,
          height: house,
          child: _market(),
        ),
        for (final companion in Companion.values)
          Positioned(
            // On both sides of the shelf.
            left: w * (companion.index.isEven ? .04 : .82),
            top: h - friend - 28,
            width: friend * 1.3,
            height: friend + 22,
            child: _friend(companion, friend),
          ),
        IgnorePointer(child: CustomPaint(painter: BurstPainter(_bursts, _now))),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: shelf,
          child: Shelf(farm: _farm, height: shelf),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Align(alignment: Alignment.topCenter, child: _hud()),
        ),
      ],
    );
  }

  Widget _hud() => Row(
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
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 78),
          child: SingleChildScrollView(child: CrowSays(_news ?? _advice)),
        ),
      ),
      const SizedBox(width: 10),
      CountChip(Icons.paid_rounded, _progress.gold, 'altın'),
      const SizedBox(width: 6),
      CountChip(Icons.water_drop_rounded, _farm.water, 'damla su'),
    ],
  );

  /// One animal. [i] keeps them from moving in unison.
  Widget _animal(Animal animal, int i) {
    if (animal == Animal.bees) {
      return Image.asset('assets/images/hive.webp', excludeFromSemantics: true);
    }
    // Now and then it lowers its head to eat.
    final eats = (_clock.value * 60 + i * 1.7) % 4 > 2.6;
    return SheetPicture(
      animal == Animal.chicken ? 'chicken_frames' : 'sheep_frames',
      columns: 2,
      column: eats ? 1 : 0,
    );
  }

  static const _spots = [Offset(.36, .52), Offset(.66, .46), Offset(.54, .74)];

  Widget _pen(Animal animal, double width, double height, Offset at) {
    final pen = _farm.pen(animal);
    final now = _seconds;
    final ready = pen.isReady(now);
    final busy = pen.isBusy(now);
    final size = height * (animal == Animal.chicken ? .50 : .62);
    return MouseRegion(
      onEnter: (_) => setState(() => _timed = animal),
      onExit: (_) => setState(() => _timed = null),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Tappable(
              label: pen.count == 0
                  ? '${animal.label}, ${animal.price} altın'
                  : ready
                  ? '${animal.label}, ${animal.product.label} hazır'
                  : busy
                  ? '${animal.label}, '
                        '${(pen.secondsLeft(now) / 60).ceil()} dakika sonra '
                        'hazır'
                  : '${animal.label}, acıktı',
              onTap: () => _care(animal, at),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    top: height * .12,
                    width: width,
                    height: height,
                    child: Image.asset(
                      'assets/images/pen.webp',
                      excludeFromSemantics: true,
                      opacity: AlwaysStoppedAnimation(pen.count == 0 ? .6 : 1),
                    ),
                  ),
                  for (var i = 0; i < max(1, pen.count); i++)
                    Positioned(
                      left:
                          _spots[i].dx * width -
                          size / 2 +
                          sin(_clock.value * 60 * .5 + i * 2) * width * .02,
                      top: height * (.12 + _spots[i].dy) - size * .85,
                      width: size,
                      height: size,
                      child: Opacity(
                        opacity: pen.count == 0 ? .5 : 1,
                        child: _animal(animal, i),
                      ),
                    ),
                  if (animal == Animal.bees && pen.count > 0)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _BeesPainter(_clock.value * 60),
                      ),
                    ),
                  if (ready)
                    Positioned(
                      left: width / 2 - 24,
                      top: -16 + (_still ? 0 : sin(_clock.value * 60 * 4) * 4),
                      width: 48,
                      height: 48,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: Palette.paper,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Color(0x66000000), blurRadius: 6),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: GoodPicture(animal.product),
                        ),
                      ),
                    ),
                  if (busy && _timed == animal)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: Center(child: CountdownChip(pen.secondsLeft(now))),
                    ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: busy
                        ? SizedBox(
                            width: width * .6,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: LinearProgressIndicator(
                                value:
                                    1 -
                                    pen.secondsLeft(now) / Plant.growSeconds,
                                minHeight: 8,
                                color: const Color(0xFF7ED957),
                                backgroundColor: const Color(0xCC0D242B),
                              ),
                            ),
                          )
                        : FittedBox(
                            child: pen.count == 0
                                ? SignTag(
                                    '${animal.label}: ${animal.price} altın',
                                    bright: _progress.canBuy(animal),
                                  )
                                : ready
                                ? const SignTag('Topla!', bright: true)
                                : SignTag(
                                    '${animal.feed.label} ver',
                                    icon: Icons.restaurant_rounded,
                                    bright: _farm.canFeed(animal),
                                  ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          if (pen.count > 0 && pen.count < Pen.limit)
            Positioned(
              right: -4,
              top: height * .62,
              child: IconButton(
                tooltip: '${animal.label} al',
                onPressed: () => _offer(animal),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xE00D242B),
                  foregroundColor: Palette.lamp,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
        ],
      ),
    );
  }

  Widget _market() {
    final built = _progress.buildings.contains(Building.market);
    final open = isOpen(_progress, Building.market);
    final sign = Tappable(
      label: built
          ? 'Pazar yeri'
          : open
          ? 'Pazar yeri, ${Building.market.price} altın'
          : 'Pazar yeri, kilitli',
      onTap: _visitMarket,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: built
                  ? 1
                  : open
                  ? .55
                  : .32,
              child: BuildingPicture(
                Building.market,
                level: _progress.level(Building.market),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: FittedBox(
              child: SignTag(
                built || !open
                    ? 'Pazar yeri'
                    : '${Building.market.price} altın',
                icon: built
                    ? null
                    : open
                    ? Icons.construction_rounded
                    : Icons.lock_rounded,
                bright: built || open && _progress.canBuild(Building.market),
              ),
            ),
          ),
        ],
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: sign),
        if (built)
          Positioned(
            right: 0,
            top: 0,
            child: IconButton(
              tooltip: 'Pazar yerini büyüt',
              onPressed: _growMarket,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xE00D242B),
                foregroundColor: Palette.lamp,
                minimumSize: const Size(48, 48),
              ),
              icon: const Icon(Icons.star_rounded),
            ),
          ),
      ],
    );
  }

  Future<void> _growMarket() async {
    GameAudio.instance.play(Sfx.tap);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: GamePanel(
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: BuildingPicture(
                      Building.market,
                      level: _progress.level(Building.market),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 6,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Pazar yeri',
                                style: TextStyle(
                                  fontSize: 25,
                                  height: 1.2,
                                  fontWeight: FontWeight.w800,
                                  color: Palette.lamp,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Kapat',
                              color: Palette.paper,
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        LevelOffer(
                          progress: _progress,
                          building: Building.market,
                          onUpgrade: () => Navigator.of(context).pop(true),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || yes != true) return;
    widget.store.update((now) => now.upgrade(Building.market));
    GameAudio.instance
      ..play(Sfx.coins)
      ..play(Sfx.freed);
    setState(
      () => _news = 'Pazar yerimiz büyüdü! Müşteriler daha cömert olur.',
    );
  }

  Widget _friend(Companion companion, double size) {
    final owned = _progress.companions.contains(companion);
    final active = _progress.companion == companion;
    final turn = _clock.value * 60 + companion.index;
    return Tappable(
      label: active
          ? '${companion.kind} ${companion.label}, yanında'
          : owned
          ? '${companion.kind} ${companion.label}, yanına çağır'
          : '${companion.kind} ${companion.label}, ${companion.price} altın',
      onTap: () => _meet(companion),
      child: Column(
        children: [
          SizedBox(
            height: size,
            child: Opacity(
              opacity: owned ? 1 : .55,
              child: Transform.translate(
                offset: Offset(0, owned ? -4 * sin(turn * 2).abs() : 0),
                child: Image.asset(
                  'assets/images/${companion.name}.webp',
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 22,
            child: FittedBox(
              child: SignTag(
                active
                    ? 'Yanında'
                    : owned
                    ? companion.label
                    : '${companion.price} altın',
                icon: active ? Icons.favorite_rounded : null,
                bright: active || _progress.canAdopt(companion),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A few bees around the hives.
class _BeesPainter extends CustomPainter {
  _BeesPainter(this.seconds);

  final double seconds;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 6; i++) {
      final t = seconds * (1.1 + i * .13) + i * 2;
      final at = Offset(
        size.width * (.5 + .34 * cos(t) * cos(t * .37)),
        size.height * (.34 + .20 * sin(t * 1.3)),
      );
      final s = size.height * .022;
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: at - Offset(0, s),
            width: s * 1.6,
            height: s * 1.8 * sin(seconds * 40 + i).abs(),
          ),
          Paint()..color = const Color(0xB3FFFFFF),
        )
        ..drawOval(
          Rect.fromCenter(center: at, width: s * 2.6, height: s * 1.7),
          Paint()..color = const Color(0xFFFFC145),
        )
        ..drawRect(
          Rect.fromCenter(center: at, width: s * .5, height: s * 1.6),
          Paint()..color = const Color(0xFF3A2410),
        );
    }
  }

  @override
  bool shouldRepaint(_BeesPainter old) => true;
}
