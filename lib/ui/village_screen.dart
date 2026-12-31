import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/castles.dart';
import '../content/village_unlocks.dart';
import '../content/word_book.dart';
import '../data/progress_store.dart';
import '../domain/farm.dart';
import '../domain/progress.dart';
import '../domain/ware.dart';
import 'bakery_screen.dart';
import 'barracks_screen.dart';
import 'canteen_screen.dart';
import 'game_widgets.dart';
import 'lab_screen.dart';
import 'library_screen.dart';
import 'mill_screen.dart';
import 'job_screen.dart';
import 'pasture_screen.dart';
import 'practice_screen.dart';
import 'school_screen.dart';
import 'theme.dart';
import 'village_widgets.dart';
import 'word_book_screen.dart';

/// The player's village: buildings bought with gold, a field to sow, water and
/// pick by hand, jobs for gold, and a plane that brings seeds. Pops with the
/// index of a castle when the player wants to see it on the land map.
class VillageScreen extends StatefulWidget {
  const VillageScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<VillageScreen> createState() => _VillageScreenState();
}

/// What the player is holding: seeds of one kind, or the watering can.
sealed class _Tool {
  const _Tool();
}

class _Seeds extends _Tool {
  const _Seeds(this.crop);
  final Crop crop;

  @override
  bool operator ==(Object other) => other is _Seeds && other.crop == crop;

  @override
  int get hashCode => crop.hashCode;
}

class _Can extends _Tool {
  const _Can();
}

class _VillageScreenState extends State<VillageScreen>
    with TickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 1),
  );
  late final _plane = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4600),
  );
  late final _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  final _stage = GlobalKey();
  final _bursts = <Burst>[];
  Timer? _takeOff;
  Timer? _feastOver;

  /// Moves the countdowns on when nothing else is animated.
  Timer? _tick;
  Timer? _timerOver;

  /// The bed whose countdown is showing, under a mouse or after a tap.
  int? _timed;

  /// A crate stands on the ground, waiting to be opened.
  var _landed = false;
  var _feast = false;

  /// Something that just happened. Without it the crow gives advice.
  String? _news;

  /// Picked by tapping, for players who do not drag.
  _Tool? _chosen;

  /// Being dragged, and where.
  _Tool? _carried;
  Offset _at = Offset.zero;

  /// The bed under the finger, so that one pass counts once.
  int? _over;
  List<Rect> _beds = const [];

  Progress get _progress => widget.store.value;
  Farm get _farm => _progress.farm;
  bool get _still => MediaQuery.disableAnimationsOf(context);
  int get _seconds => widget.store.seconds();
  double get _now => (_clock.lastElapsedDuration?.inMilliseconds ?? 0) / 1000;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still) {
      _landed = _farm.crates > 0;
      _tick ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (_farm.beds.any((p) => p != null && !p.isRipe(_seconds - 1))) {
          setState(() {});
        }
      });
    } else if (!_clock.isAnimating) {
      _clock.repeat();
      _expectPlane();
    }
  }

  @override
  void dispose() {
    _takeOff?.cancel();
    _feastOver?.cancel();
    _tick?.cancel();
    _timerOver?.cancel();
    _clock.dispose();
    _plane.dispose();
    _drop.dispose();
    super.dispose();
  }

  /// Sends the plane if there is a crate to bring.
  void _expectPlane() {
    if (_farm.crates == 0 || _landed || _plane.isAnimating) return;
    if (_still) {
      setState(() => _landed = true);
      return;
    }
    _takeOff?.cancel();
    _takeOff = Timer(const Duration(milliseconds: 900), () async {
      if (!mounted) return;
      GameAudio.instance.play(Sfx.plane);
      unawaited(_plane.forward(from: 0).orCancel.catchError((_) {}));
      await Future<void>.delayed(_plane.duration! * .5);
      if (!mounted) return;
      await _drop.forward(from: 0).orCancel.catchError((_) {});
      if (!mounted) return;
      GameAudio.instance.play(Sfx.plant);
      setState(() {
        _landed = true;
        _drop.value = 0;
      });
    });
  }

  void _open(Offset at) {
    final crops = _farm.nextCrate;
    widget.store.update((now) => now.copyWith(farm: now.farm.openCrate()));
    GameAudio.instance.play(Sfx.unlock);
    setState(() {
      _landed = false;
      _burst(at, Palette.lamp);
      _news =
          'Sandıktan ${crops.length} tohum çıktı: '
          '2 ${crops.first.label.toLowerCase()}, '
          '1 ${crops.last.label.toLowerCase()}. '
          'Tohumu tut, toprağın üstünde gezdir!';
    });
    _expectPlane();
  }

  void _burst(Offset at, Color color, {bool falls = false}) {
    if (_still) return;
    _bursts
      ..removeWhere((b) => _now - b.start > BurstPainter.life)
      ..add(Burst(at, _now, color, falls: falls));
  }

  /// Uses a tool on a bed. Nothing happens when it does not fit.
  void _use(int bed, _Tool? tool) {
    final at = bed < _beds.length ? _beds[bed].center : Offset.zero;
    void change(Farm Function(Farm) step) =>
        widget.store.update((now) => now.copyWith(farm: step(now.farm)));
    if (!isBedOpen(_progress, bed)) {
      setState(() => _news = _need(unlockOfBed(bed)!, 'Bu tarlayı'));
      return;
    }
    final now = _seconds;
    if (_farm.canPick(bed, now)) {
      final mill = _progress.buildings.contains(Building.mill);
      widget.store.update((progress) => progress.pick(bed, now));
      GameAudio.instance.play(mill ? Sfx.coins : Sfx.region);
      setState(() {
        _news = null;
        _burst(at, Palette.lamp);
      });
      return;
    }
    switch (tool) {
      case _Seeds(:final crop) when _farm.canSow(bed, crop):
        change((farm) => farm.sow(bed, crop, now));
        GameAudio.instance.play(Sfx.plant);
        setState(() {
          _news = null;
          _burst(at, const Color(0xFF7A4E2A));
        });
      case _Can() when _farm.canWater(bed, now):
        change((farm) => farm.pour(bed, now));
        GameAudio.instance.play(Sfx.water);
        setState(() {
          _news = null;
          _burst(at, const Color(0xFF6CC8F0), falls: true);
        });
      case _:
    }
  }

  /// A tap picks the fitting tool by itself.
  void _tapBed(int bed) {
    if (!isBedOpen(_progress, bed)) return _use(bed, null);
    if (_farm.beds[bed] != null) {
      _use(bed, const _Can());
      _showTimer(bed);
      return;
    }
    final chosen = _chosen;
    final crop = chosen is _Seeds && _farm.seedsOf(chosen.crop) > 0
        ? chosen.crop
        : Crop.values.where((c) => _farm.seedsOf(c) > 0).firstOrNull;
    if (crop != null) _use(bed, _Seeds(crop));
  }

  /// Shows the countdown for a while, for players without a mouse.
  void _showTimer(int bed) {
    _timerOver?.cancel();
    _timerOver = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _timed = null);
    });
    setState(() => _timed = bed);
  }

  String _need(Unlock unlock, String what) =>
      '$what açmak için diyar haritasında '
      '${unlock.castleFor(_progress).name} çevresinde '
      '${unlock.regions} bölge kurtaralım. '
      'Şu an: ${min(unlock.regions, unlock.freed(_progress))}/${unlock.regions}';

  void _carry(_Tool tool, Offset global) {
    final stage = _stage.currentContext!.findRenderObject()! as RenderBox;
    final at = stage.globalToLocal(global);
    setState(() {
      _carried = tool;
      _at = at;
    });
    final bed = _beds.indexWhere((rect) => rect.contains(at));
    if (bed == _over) return;
    _over = bed;
    if (bed == -1) return;
    _use(bed, tool);
    if (_farm.beds[bed] != null) _showTimer(bed);
  }

  void _letGo() => setState(() {
    _carried = null;
    _over = null;
  });

  Future<void> _job() async {
    final finished = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => JobScreen(store: widget.store)),
    );
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    setState(() => _news = null);
    if (finished ?? false) _expectPlane();
  }

  void _build(Building building) {
    widget.store.update((now) => now.build(building));
    GameAudio.instance
      ..play(Sfx.coins)
      ..play(Sfx.freed);
    setState(() {
      _news = switch (building) {
        Building.library =>
          'Kütüphanemiz açıldı! Sisli sayfaları burada okuruz.',
        Building.barracks => 'Kışla hazır! Okçu ve Kalkancı artık yanımızda.',
        Building.canteen =>
          'Yemekhane açıldı! ${Building.mealFood} yiyecek toplayınca halka '
              'sofra kurarız.',
        Building.mill => 'Değirmen dönüyor! Artık ekinler altın da getirir.',
        Building.bakery =>
          'Fırınımız tütüyor! ${Farm.wheatPerBatch} buğday getir, birlikte '
              'ekmek yapalım.',
        Building.school => 'Okulumuz açıldı! Zil çaldı, öğretmenimiz sensin.',
        Building.lab =>
          'Laboratuvarımız hazır! Gel, gölgeyi ve kaldıracı deneyelim.',
        Building.market => '',
      };
    });
  }

  void _upgrade(Building building) {
    widget.store.update((now) => now.upgrade(building));
    GameAudio.instance
      ..play(Sfx.coins)
      ..play(Sfx.freed);
    setState(
      () => _news = _progress.level(building) == Building.levels
          ? '${building.label} artık en güzel hâlinde. Bayraklara bak!'
          : '${building.label} büyüdü! Önüne çiçekler ve fenerler geldi.',
    );
  }

  /// Goes into a building.
  Future<void> _enter(Widget screen) async {
    final army = _progress.army;
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => screen));
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    // Whoever was fed celebrates in the square.
    _feastOver?.cancel();
    final fed = _progress.army > army;
    if (fed && !_still) {
      _feastOver = Timer(const Duration(seconds: 6), () {
        if (mounted) setState(() => _feast = false);
      });
    }
    setState(() {
      _news = null;
      _feast = fed && !_still;
    });
  }

  Future<void> _teach() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => SchoolScreen(store: widget.store)),
    );
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    setState(() => _news = null);
  }

  Future<void> _bake() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => BakeryScreen(store: widget.store)),
    );
    if (mounted) setState(() => _news = null);
  }

  Future<void> _practice(FoggyPage page) async {
    final learned = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PracticeScreen(store: widget.store, page: page),
      ),
    );
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    setState(() {
      _news = switch (learned) {
        true => 'Sayfa aydınlandı! Bu konu artık sende.',
        false => 'Aferin! İki gün sonra bir kez daha bakarsak sayfa açılacak.',
        null => 'Olsun. Bu sayfaya yarın yeniden bakarız.',
      };
    });
  }

  /// The next useful thing to do.
  String get _advice {
    final now = _seconds;
    final growing = _farm.beds.any((p) => p != null && !p.isRipe(now));
    final room = [
      for (var i = 0; i < Farm.bedCount; i++)
        if (_farm.beds[i] == null && isBedOpen(_progress, i)) i,
    ].isNotEmpty;
    return _plane.isAnimating || _drop.isAnimating
        ? 'Bak, uçak geliyor! Bize tohum getiriyor.'
        : _landed
        ? 'Uçak bize tohum getirdi! Sandığa dokun.'
        : _farm.beds.any((plant) => plant?.isRipe(now) ?? false)
        ? 'Ekinler olgunlaştı! Dokun ve topla.'
        : _progress.canBake
        ? 'Buğdayımız hazır. Fırında ekmek pişirelim mi?'
        : _progress.canServe
        ? 'Yiyeceğimiz yeter Komutanım. Yemekhanede sofra kuralım!'
        : _farm.seeds.values.any((n) => n > 0) && room
        ? 'Tohumu tut, toprağın üstünde gezdir!'
        : growing && _farm.water > 0
        ? 'Ekinler büyüyor. Su verirsek daha çabuk olgunlaşır!'
        : growing
        ? 'Ekinler büyüyor. Her doğru cevap su kazandırır, su da onları '
              'hızlandırır.'
        : Building.values.any(
            (b) =>
                b != Building.market &&
                _progress.canBuild(b) &&
                isOpen(_progress, b),
          )
        ? 'Altınımız birikti. Yeni bir bina kuralım mı?'
        : 'Panodaki köy işlerini yapalım. Hem altın hem tohum kazanırız!';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: LayoutBuilder(
      builder: (_, box) => AnimatedBuilder(
        animation: Listenable.merge([_clock, _plane, _drop]),
        builder: (_, _) => _village(box.biggest),
      ),
    ),
  );

  static const _picture = Size(1742, 972);

  Widget _village(Size size) {
    final Size(width: w, height: h) = size;
    // The ground is a picture; heights are given as parts of it.
    final tall = max(h, w * _picture.height / _picture.width);
    double y(double part) => part * tall - (tall - h) * .75;

    final house = min(h * .37, w * .165);
    final bed = min(w * .137, h * .32);
    final tray = min(66.0, h * .19);
    final bedTop = h - tray - 4 - BedPicture.heightFor(bed);
    final left = (w - bed * Farm.bedCount * 1.03) / 2;
    _beds = [
      for (var i = 0; i < Farm.bedCount; i++)
        Rect.fromLTWH(
          left + i * bed * 1.03,
          bedTop,
          bed,
          BedPicture.heightFor(bed),
        ),
    ];
    final crate = Offset(w * .487, y(.675));
    const places = {
      Building.library: .088,
      Building.barracks: .252,
      Building.bakery: .575,
      Building.canteen: .742,
      Building.mill: .905,
    };
    final hill = house * .66;
    Rect onHill(double x) =>
        Rect.fromLTWH(w * x - hill / 2, y(.455) - hill * .94, hill, hill);
    final back = {Building.school: onHill(.358), Building.lab: onHill(.470)};
    return Stack(
      key: _stage,
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/village.webp',
          fit: BoxFit.cover,
          alignment: const Alignment(0, .5),
          excludeFromSemantics: true,
        ),
        for (final (ware, x, foot, size) in _decorations)
          if (_progress.wares.contains(ware))
            Positioned(
              left: w * x - house * size / 2,
              top: y(foot) - house * size * .93,
              width: house * size,
              height: house * size,
              child: Image.asset(
                'assets/images/${ware.picture}.webp',
                excludeFromSemantics: true,
              ),
            ),
        // The school and the laboratory stand further back, on the hill.
        for (final MapEntry(key: building, value: rect) in back.entries) ...[
          Positioned.fromRect(rect: rect, child: _house(building)),
          Positioned.fromRect(rect: rect, child: _sign(building)),
        ],
        for (final MapEntry(key: building, value: x) in places.entries)
          Positioned(
            left: w * x - house / 2,
            top: y(.635) - house * .94,
            width: house,
            height: house,
            child: _house(building),
          ),
        Positioned(
          left: w * .413 - house * .36,
          top: y(.655) - house * .72,
          width: house * .72,
          height: house * .72,
          child: _board(),
        ),
        IgnorePointer(
          child: CustomPaint(
            painter: VillagersPainter(
              seconds: _clock.value * 60,
              count: min(14, 3 + _progress.army ~/ 12),
              road: y(.66),
              feast: _feast ? w * places[Building.canteen]! : null,
            ),
          ),
        ),
        for (final MapEntry(key: building, value: x) in places.entries)
          Positioned(
            left: w * x - house / 2,
            top: y(.635) - house * .94,
            width: house,
            height: house,
            child: _sign(building),
          ),
        Positioned(
          left: w * .413 - house * .36,
          top: y(.655) - house * .72,
          width: house * .72,
          height: house * .72,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FittedBox(child: _tag('Köy işleri', bright: true)),
              ),
            ),
          ),
        ),
        for (final (i, rect) in _beds.indexed)
          Positioned.fromRect(rect: rect, child: _bed(i, bed)),
        if (_landed)
          Positioned(
            left: crate.dx - house * .24,
            top: crate.dy - house * .42,
            width: house * .48,
            height: house * .48,
            child: _crate(crate),
          ),
        IgnorePointer(child: CustomPaint(painter: BurstPainter(_bursts, _now))),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: tray,
          child: _tray(tray),
        ),
        Positioned(
          left: 10,
          bottom: 4,
          width: min(150, w * .15),
          height: tray - 4,
          child: GameButton(
            onTap: _decorate,
            color: const Color(0xFFE9D8AE),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: const FittedBox(
              child: Row(
                children: [
                  Icon(Icons.local_florist_rounded, size: 24),
                  SizedBox(width: 4),
                  Text(
                    'Süsle',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 10,
          bottom: 4,
          width: min(150, w * .15),
          height: tray - 4,
          child: _pastureSign(),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Align(alignment: Alignment.topCenter, child: _hud()),
        ),
        if (_plane.isAnimating) _flight(size),
        if (_drop.isAnimating) _parachute(size, crate, house),
        if (_carried case final tool?) _inHand(tool, bed),
      ],
    );
  }

  /// Where each decoration stands: across, height of its foot in the picture,
  /// and size next to a house.
  static const _decorations = [
    (Ware.flags, .823, .535, .62),
    (Ware.flowers, .170, .575, .42),
    (Ware.park, .660, .560, .60),
    (Ware.fountain, .340, .590, .46),
    (Ware.lamps, .022, .655, .55),
    (Ware.lamps, .982, .655, .55),
  ];

  Future<void> _decorate() async {
    GameAudio.instance.play(Sfx.tap);
    final ware = await showDialog<Ware>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: GamePanel(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Köyümüzü süsleyelim',
                          style: TextStyle(
                            fontSize: 24,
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
                  Row(
                    children: [
                      for (final ware in Ware.of(WareKind.decoration))
                        Expanded(child: _offer(ware, context)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (ware == null || !mounted) return;
    widget.store.update((now) => now.get(ware));
    GameAudio.instance
      ..play(Sfx.coins)
      ..play(Sfx.freed);
    setState(() => _news = '${ware.label} köyümüze çok yakıştı!');
  }

  Widget _offer(Ware ware, BuildContext context) {
    final owned = _progress.wares.contains(ware);
    final able = _progress.canGet(ware);
    return Tappable(
      label: owned
          ? '${ware.label}, köyde'
          : '${ware.label}, ${ware.price} altın',
      onTap: able ? () => Navigator.of(context).pop(ware) : null,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Opacity(
                opacity: owned || able ? 1 : .5,
                child: Image.asset(
                  'assets/images/${ware.picture}.webp',
                  excludeFromSemantics: true,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                ware.label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            FittedBox(
              child: SignTag(
                owned ? 'Köyde' : '${ware.price} altın',
                icon: owned ? Icons.check_rounded : null,
                bright: able,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pastureSign() => Badge(
    isLabelVisible: _pastureNews,
    smallSize: 15,
    backgroundColor: Palette.brick,
    child: GameButton(
      onTap: _openPasture,
      color: const Color(0xFF2F7F86),
      ink: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: const FittedBox(
        child: Row(
          children: [
            Text(
              'Çiftlik',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            Icon(Icons.chevron_right_rounded, size: 26),
          ],
        ),
      ),
    ),
  );

  /// Animals that are hungry or have something to give.
  bool get _pastureNews =>
      _progress.canBuild(Building.market) &&
          isOpen(_progress, Building.market) ||
      Animal.values.any(
        (animal) =>
            _farm.canFeed(animal) || _farm.pen(animal).isReady(_seconds),
      );

  Future<void> _openPasture() async {
    final castle = await Navigator.of(context).push<int>(
      MaterialPageRoute(builder: (_) => PastureScreen(store: widget.store)),
    );
    if (!mounted) return;
    if (castle != null) return Navigator.of(context).pop(castle);
    setState(() => _news = null);
  }

  Widget _hud() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      IconButton(
        tooltip: 'Kampa dön',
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
      CountChip(Icons.restaurant_rounded, _farm.food, 'yiyecek'),
    ],
  );

  Widget _tappable({
    required String label,
    required VoidCallback? onTap,
    required Widget child,
  }) => Tappable(label: label, onTap: onTap, child: child);

  Widget _house(Building building) {
    final built = _progress.buildings.contains(building);
    return _tappable(
      label: built
          ? building.label
          : isOpen(_progress, building)
          ? '${building.label}, ${building.price} altın'
          : '${building.label}, kilitli',
      onTap: () => _visit(building),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: built
                  ? 1
                  : isOpen(_progress, building)
                  ? .5
                  : .28,
              child: BuildingPicture(
                building,
                level: _progress.level(building),
                frame: built ? (_clock.value * 480).floor() % 8 : 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Name or price, in front of the villagers.
  Widget _sign(Building building) {
    final built = _progress.buildings.contains(building);
    final open = isOpen(_progress, building);
    final ready = open && _progress.canBuild(building);
    final news =
        built &&
        switch (building) {
          Building.library => _progress.pages.any(
            (page) => page.due <= widget.store.today(),
          ),
          Building.canteen => _progress.canServe,
          Building.bakery => _progress.canBake,
          _ => false,
        };
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: const Alignment(0, .98),
          child: FittedBox(
            child: _tag(
              built || !open ? building.label : '${building.price} altın',
              icon: built
                  ? null
                  : open
                  ? Icons.construction_rounded
                  : Icons.lock_rounded,
              bright: ready || news,
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(String text, {IconData? icon, bool bright = false}) =>
      SignTag(text, icon: icon, bright: bright);

  Widget _board() => _tappable(
    label: 'Köy işleri',
    onTap: _job,
    child: Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/job_board.webp',
            excludeFromSemantics: true,
          ),
        ),
      ],
    ),
  );

  Widget _bed(int i, double width) {
    final plant = _farm.beds[i];
    final now = _seconds;
    final open = isBedOpen(_progress, i);
    final left = plant?.secondsLeft(now) ?? 0;
    final growing = plant != null && left > 0;
    return MouseRegion(
      onEnter: (_) => setState(() => _timed = i),
      onExit: (_) => setState(() => _timed = null),
      child: _tappable(
        label: !open
            ? '${i + 1}. tarla, kilitli'
            : plant == null
            ? '${i + 1}. tarla, boş'
            : growing
            ? '${i + 1}. tarla, ${plant.crop.label}, '
                  '${(left / 60).ceil()} dakika sonra hazır'
            : '${i + 1}. tarla, ${plant.crop.label}, toplanacak',
        onTap: () => _tapBed(i),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            BedPicture(
              plant: plant,
              stage: plant?.stage(now) ?? 0,
              width: width,
              open: open,
            ),
            if (growing)
              Positioned(
                left: width * .08,
                right: width * .08,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: 1 - left / Plant.growSeconds,
                    minHeight: 7,
                    color: const Color(0xFF7ED957),
                    backgroundColor: const Color(0xCC0D242B),
                  ),
                ),
              ),
            if (plant != null && !growing)
              Positioned(
                right: width * .02,
                bottom: 0,
                child: const Icon(
                  Icons.shopping_basket_rounded,
                  size: 22,
                  color: Palette.lamp,
                  shadows: [Shadow(blurRadius: 5)],
                ),
              ),
            if (growing && _timed == i)
              Positioned(
                left: 0,
                right: 0,
                top: width * .16,
                child: Center(child: CountdownChip(left)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _crate(Offset at) => _tappable(
    label: 'Tohum sandığını aç',
    onTap: () => _open(at),
    child: Transform.translate(
      offset: Offset(0, -6 * sin(_clock.value * 60 * 4).abs()),
      child: Image.asset(
        'assets/images/crate.webp',
        excludeFromSemantics: true,
      ),
    ),
  );

  Widget _tray(double height) => Center(
    child: Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xD90D242B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x66FFC145), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final crop in Crop.values)
            _tool(
              _Seeds(crop),
              '${crop.label} tohumu',
              _farm.seedsOf(crop),
              height,
              SheetPicture('seeds', columns: 4, column: crop.index),
            ),
          Container(
            width: 2,
            height: height * .5,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: const Color(0x55FFC145),
          ),
          _tool(
            const _Can(),
            'Su kabı',
            _farm.water,
            height,
            Image.asset(
              'assets/images/watering_can.webp',
              excludeFromSemantics: true,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _tool(
    _Tool tool,
    String label,
    int count,
    double height,
    Widget picture,
  ) {
    final chosen = _chosen == tool;
    return Semantics(
      button: true,
      selected: chosen,
      label: '$label, $count tane',
      excludeSemantics: true,
      onTap: () => setState(() => _chosen = tool),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          GameAudio.instance.play(Sfx.tap);
          _chosen = tool;
        }),
        onPanStart: count == 0 ? null : (d) => _carry(tool, d.globalPosition),
        onPanUpdate: count == 0 ? null : (d) => _drag(tool, d.globalPosition),
        onPanEnd: count == 0 ? null : (_) => _letGo(),
        onPanCancel: count == 0 ? null : _letGo,
        child: Container(
          width: max(50, height * 1.05),
          height: max(48, height - 8),
          decoration: BoxDecoration(
            color: chosen ? const Color(0x40FFC145) : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                right: 8,
                child: Opacity(
                  opacity: count == 0 ? .35 : 1,
                  child: Center(
                    child: AspectRatio(aspectRatio: 1, child: picture),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 2,
                child: _tag('$count', bright: count > 0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The tool stays in the hand even when its last seed is gone.
  void _drag(_Tool tool, Offset global) {
    if (_carried != null) _carry(tool, global);
  }

  Widget _inHand(_Tool tool, double size) => Positioned(
    left: _at.dx - size * .5,
    top: _at.dy - size * .85,
    width: size * .9,
    height: size * .9,
    child: IgnorePointer(
      child: switch (tool) {
        _Seeds(:final crop) => SheetPicture(
          'seeds',
          columns: 4,
          column: crop.index,
        ),
        _Can() => Transform.rotate(
          angle: .45,
          child: Image.asset(
            'assets/images/watering_can.webp',
            excludeFromSemantics: true,
          ),
        ),
      },
    ),
  );

  Offset _planeAt(Size size, double t) => Offset(
    size.width * (-.25 + t * 1.6),
    size.height * (.27 - .10 * sin(t * pi)),
  );

  Widget _flight(Size size) {
    final width = size.height * .46;
    final at = _planeAt(size, _plane.value);
    return Positioned(
      left: at.dx - width / 2,
      top: at.dy - width * .35,
      width: width,
      height: width * .7,
      child: IgnorePointer(
        child: Transform.rotate(
          angle: (_plane.value - .5) * .16 + sin(_clock.value * 60 * 3) * .03,
          child: SheetPicture(
            'plane_frames',
            columns: 4,
            column: (_clock.value * 60 * 24).floor() % 4,
          ),
        ),
      ),
    );
  }

  Widget _parachute(Size size, Offset ground, double house) {
    final t = _drop.value;
    final from = _planeAt(size, .5) + Offset(0, size.height * .04);
    final width = house * .85;
    final x = from.dx + (ground.dx - from.dx) * Curves.easeOut.transform(t);
    final y = from.dy + (ground.dy - width * .28 - from.dy) * t;
    return Positioned(
      left: x - width / 2,
      top: y - width / 2,
      width: width,
      height: width,
      child: IgnorePointer(
        child: Transform.scale(
          scale: min(1, .3 + t * 4),
          child: Transform.rotate(
            angle: sin(t * 9) * .16 * (1 - t),
            child: Image.asset(
              'assets/images/crate_air.webp',
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }

  /// Opens the panel of a building.
  Future<void> _visit(Building building) async {
    GameAudio.instance.play(Sfx.tap);
    final village = Navigator.of(context);
    final action = await showDialog<VoidCallback>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: GamePanel(
            child: _panel(building, (act) => Navigator.of(context).pop(act)),
          ),
        ),
      ),
    );
    if (!mounted || action == null) return;
    action == _showOnMap ? village.pop(unlockOf(building)!.castle) : action();
  }

  /// Stands for leaving the village for the land map.
  static void _showOnMap() {}

  Widget _panel(Building building, void Function(VoidCallback) choose) {
    final built = _progress.buildings.contains(building);
    final missing = building.price - _progress.gold;
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: AspectRatio(
            aspectRatio: 1,
            child: BuildingPicture(building, level: _progress.level(building)),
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
                    Expanded(
                      child: Text(
                        building.label,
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
                if (built) ...[
                  ...switch (building) {
                    Building.library => [
                      _inside(choose, LibraryScreen(store: widget.store)),
                      const SizedBox(height: 8),
                      ..._pages(choose),
                      const SizedBox(height: 6),
                      _words(choose),
                    ],
                    Building.barracks => [
                      _text(building.purpose),
                      const SizedBox(height: 10),
                      _inside(choose, BarracksScreen(store: widget.store)),
                    ],
                    Building.canteen => _meal(choose),
                    Building.bakery => _oven(choose),
                    Building.school => [
                      _text(building.purpose),
                      const SizedBox(height: 10),
                      GameButton.text('Derse gir', onTap: () => choose(_teach)),
                    ],
                    Building.lab => [
                      _text(building.purpose),
                      const SizedBox(height: 10),
                      _inside(choose, LabScreen(store: widget.store)),
                    ],
                    Building.mill => [
                      _text(building.purpose),
                      const SizedBox(height: 10),
                      _inside(choose, MillScreen(store: widget.store)),
                    ],
                    Building.market => [_text(building.purpose)],
                  },
                  LevelOffer(
                    progress: _progress,
                    building: building,
                    onUpgrade: () => choose(() => _upgrade(building)),
                  ),
                ] else if (!isOpen(_progress, building)) ...[
                  _text(building.purpose),
                  const SizedBox(height: 6),
                  _text(_need(unlockOf(building)!, 'Burayı')),
                  const SizedBox(height: 10),
                  GameButton.text(
                    'Haritada göster',
                    onTap: () => choose(_showOnMap),
                  ),
                ] else ...[
                  _text(building.purpose),
                  const SizedBox(height: 10),
                  GameButton.text(
                    '${building.price} altına kur',
                    sound: null,
                    onTap: _progress.canBuild(building)
                        ? () => choose(() => _build(building))
                        : null,
                  ),
                  if (missing > 0) ...[
                    const SizedBox(height: 6),
                    _text(
                      '$missing altın daha gerek. Köy işleri altın kazandırır.',
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _text(String text) =>
      Text(text, style: const TextStyle(fontSize: 16.5, height: 1.3));

  List<Widget> _meal(void Function(VoidCallback) choose) => [
    _text(
      'Bir sofra ${Building.mealFood} yiyecek ister. Sende ${_farm.food} var. '
      'Karnı doyan köylüler orduya katılır.',
    ),
    const SizedBox(height: 10),
    _inside(choose, CanteenScreen(store: widget.store)),
  ];

  List<Widget> _oven(void Function(VoidCallback) choose) => [
    _text(
      'Bir tepsi ${Farm.wheatPerBatch} buğday ister. Sende '
      '${_farm.goodsOf(Good.wheat)} var. Ekmek pazarda iyi para eder.',
    ),
    const SizedBox(height: 10),
    GameButton.text(
      'Ekmek yap',
      onTap: _progress.canBake ? () => choose(_bake) : null,
    ),
  ];

  Widget _inside(void Function(VoidCallback) choose, Widget screen) =>
      GameButton.text('İçeri gir', onTap: () => choose(() => _enter(screen)));

  Widget _words(void Function(VoidCallback) choose) {
    final (known, all) = wordCount(_progress, _progress.grade!);
    return GameButton.text(
      'Söz defteri: $known / $all',
      onTap: () => choose(
        () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => WordBookScreen(progress: _progress),
          ),
        ),
      ),
    );
  }

  List<Widget> _pages(void Function(VoidCallback) choose) {
    final today = widget.store.today();
    final pages = [..._progress.pages]..sort((a, b) => a.due - b.due);
    if (pages.isEmpty) {
      return [
        _text(
          'Sisli sayfa yok. Bilemediğin bir konu olursa burada seni bekler.',
        ),
      ];
    }
    return [
      for (final page in pages)
        if (castleById(page.castleId) != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: GameButton(
              onTap: page.due <= today
                  ? () => choose(() => _practice(page))
                  : null,
              color: page.due <= today ? Palette.lamp : Palette.fog,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Column(
                children: [
                  Text(
                    page.topic,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(switch (page.due - today) {
                    <= 0 => 'Şimdi aydınlat',
                    1 => 'Yarın yeniden',
                    final days => '$days gün sonra',
                  }, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ),
    ];
  }
}
