import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/castles.dart';
import '../content/chests.dart';
import '../content/village_unlocks.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import '../domain/progress.dart';
import 'chest_screen.dart';
import 'game_widgets.dart';
import 'map_data.dart';
import 'maps/land_map.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// The whole land with every castle. Pops with the index of the castle to
/// march to, [village] to visit the village, or null.
class LandMapScreen extends StatefulWidget {
  const LandMapScreen({required this.store, required this.selected, super.key});

  /// Popped instead of a castle.
  static const village = -1;

  final ProgressStore store;

  /// Index among the castles the player can march to.
  final int selected;

  @override
  State<LandMapScreen> createState() => _LandMapScreenState();
}

/// Region on the land map by the name in `Castle.map`.
const _castleRegions = {
  'fraction': 1,
  'numbers': 2,
  'words': 3,
  'feelings': 4,
  'light': 5,
  'caravan': 6,
  'harbour': 7,
  'tongues': 8,
};

/// Where the two chests of each castle are, clear of every label.
const _hidden = {
  'fraction': [Offset(.625, .45), Offset(.715, .43)],
  'numbers': [Offset(.83, .37), Offset(.915, .31)],
  'words': [Offset(.27, .42), Offset(.36, .43)],
  'feelings': [Offset(.18, .36), Offset(.095, .30)],
};

/// Regions that open once the castles before them are free.
const _lockedRegions = {
  5: 'Işıkgöl',
  6: 'Kervanyolu',
  8: 'Tercüman Geçidi',
  7: 'Uzak Liman',
};

class _LandMapScreenState extends State<LandMapScreen>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );
  late int _index = widget.selected;
  String? _locked;

  /// Something that just happened, or a chest that waits.
  late String? _news = openChests(_progress, widget.store.today()).isEmpty
      ? null
      : 'Haritada gizli bir sandık görüyorum! Üstüne dokunalım mı?';

  Progress get _progress => widget.store.value;

  static const MapData _data = landMap;

  late final castles = openCastles(_progress);
  late final _regions = {for (var i = 0; i < castles.length; i++) _region(i)};

  bool _freed(int index) => _progress.castle(castles[index].id).freed;
  int _region(int index) => _castleRegions[castles[index].map]!;

  int _secured(int index) => min(
    BattleRules.pathLength,
    _progress.castle(castles[index].id).securedRegions,
  );

  /// How much of a region on the map is free, 0–1.
  double _share(int region) {
    for (var i = 0; i < castles.length; i++) {
      if (_region(i) == region) return _secured(i) / BattleRules.pathLength;
    }
    return 0;
  }

  /// What the castle still has to give to the village.
  String _gifts(int index) {
    final waiting = [
      for (final (regions, name) in giftsOf(castles[index]))
        if (_secured(index) < regions) '$name ($regions bölge)',
    ];
    if (index >= castlesOf(_progress.grade!).length) return 'Yola çıkalım mı?';
    return waiting.isEmpty
        ? 'Hangi kaleye yürüyelim?'
        : 'Köyümüze kazandıracakları: ${waiting.join(', ')}.';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data.precache(context);
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() {
    GameAudio.instance.play(Sfx.tap);
    _index = index;
    _locked = null;
    _news = null;
  });

  @override
  Widget build(BuildContext context) {
    final free = [
      for (var i = 0; i < castles.length; i++)
        if (_freed(i)) i,
    ].length;
    // The first chapter ends in full daylight, and it stays that way.
    final day = min(1.0, free / castlesOf(_progress.grade!).length);
    return Scaffold(
      backgroundColor: Color.lerp(
        const Color(0xFF0B2A3C),
        const Color(0xFF26698A),
        day,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          LayoutBuilder(builder: (_, box) => _land(box.biggest, day)),
          SafeArea(
            minimum: const EdgeInsets.all(10),
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                tooltip: 'Kampa dön',
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xD90D242B),
                  foregroundColor: Palette.paper,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(10),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(width: 640, child: _panel(free)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _land(Size view, double day) {
    // Leave the bottom to the panel, and never crop the land.
    final room = Size(view.width, view.height - 62);
    final w = min(room.width * 1.04, room.height * 1.1 * _data.aspect);
    final h = w / _data.aspect;
    Widget layer(String name, double opacity) => Image.asset(
      'assets/images/${_data.picture(name)}.webp',
      fit: BoxFit.fill,
      opacity: AlwaysStoppedAnimation(opacity),
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    final open = {
      for (var i = 0; i < castles.length; i++)
        if (_freed(i)) _region(i),
    };
    return Stack(
      children: [
        Positioned(
          left: (view.width - w) / 2,
          top: min(0, (room.height - h) / 2),
          width: w,
          height: h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: _soften(layer('map', 1))),
              Positioned.fill(
                child: _soften(layer('sea_night', (1 - day) * .95)),
              ),
              for (var r = 1; r <= _data.fogRects.length; r++)
                if (!open.contains(r))
                  Positioned(
                    left: _data.fogRects[r - 1].left * w,
                    top: _data.fogRects[r - 1].top * h,
                    width: _data.fogRects[r - 1].width * w,
                    height: _data.fogRects[r - 1].height * h,
                    // Castles show through, closed regions barely do, and the
                    // fog thins with every freed region.
                    child: layer(
                      'fog_$r',
                      _regions.contains(r) ? .82 - .5 * _share(r) : 1,
                    ),
                  ),
              for (final MapEntry(key: r, value: name)
                  in _lockedRegions.entries)
                if (!_regions.contains(r))
                  _place(
                    _data.centers[r],
                    Size(w, h),
                    name,
                    icon: Icons.lock_rounded,
                    onTap: () => setState(() {
                      _locked = name;
                      _news = null;
                    }),
                  ),
              _village(Size(w, h)),
              for (final chest in openChests(_progress, widget.store.today()))
                _chest(chest, Size(w, h)),
              for (var i = 0; i < castles.length; i++)
                _place(
                  _data.centers[_region(i)],
                  Size(w, h),
                  castles[i].name,
                  stars: _progress.castle(castles[i].id).bestStars,
                  freed: _freed(i) ? 0 : _secured(i),
                  selected: i == _index && _locked == null,
                  onTap: () => _select(i),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Fades the edges of a picture into the sea around it.
  Widget _soften(Widget child) {
    Shader fade(Rect rect, Alignment a, Alignment b) => LinearGradient(
      begin: a,
      end: b,
      colors: const [
        Colors.transparent,
        Colors.black,
        Colors.black,
        Colors.transparent,
      ],
      stops: const [0, .09, .91, 1],
    ).createShader(rect);
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) =>
          fade(r, Alignment.centerLeft, Alignment.centerRight),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) =>
            fade(r, Alignment.topCenter, Alignment.bottomCenter),
        child: child,
      ),
    );
  }

  /// The player's village at the last camp, with the buildings that stand.
  Widget _village(Size s) {
    final size = s.height * .17;
    final built = [
      for (final building in Building.values)
        if (_progress.buildings.contains(building)) building,
    ].take(4).toList();
    return Positioned(
      left: _data.centers[0].dx * s.width - size * 1.1,
      top: _data.centers[0].dy * s.height - size * .95,
      width: size * 2.2,
      child: Semantics(
        button: true,
        label: 'Köyüm',
        excludeSemantics: true,
        onTap: _visit,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _visit,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: size,
                child: Stack(
                  children: [
                    for (final (i, building) in built.indexed)
                      Positioned(
                        left:
                            size * (built.length == 1 ? .7 : .1 + i % 2 * .95),
                        top: size * (i ~/ 2) * .38,
                        width: size * .8,
                        height: size * .8,
                        child: BuildingPicture(
                          building,
                          level: _progress.level(building),
                        ),
                      ),
                    if (built.isEmpty)
                      const Center(
                        child: Icon(
                          Icons.cottage_rounded,
                          size: 34,
                          color: Palette.paper,
                          shadows: [Shadow(blurRadius: 6)],
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2F7F86),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Palette.paper, width: 2),
                ),
                child: const Text(
                  'Köyüm',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A chest near its castle, on the side of the fog that has cleared.
  Widget _chest(Chest chest, Size s) {
    final at = _hidden[chest.castle.map]![Chest.hiding.indexOf(chest.regions)];
    final size = max(50.0, s.height * .13);
    return Positioned(
      left: at.dx * s.width - size / 2,
      top: at.dy * s.height - size / 2,
      width: size,
      height: size,
      child: Tappable(
        label: 'Gizli sandık, ${chest.castle.name}',
        onTap: () => _tryChest(chest),
        child: AnimatedBuilder(
          animation: _clock,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, -5 * _clock.value),
            child: child,
          ),
          child: const SheetPicture('chest', columns: 2),
        ),
      ),
    );
  }

  Future<void> _tryChest(Chest chest) async {
    GameAudio.instance.play(Sfx.tap);
    final open = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ChestScreen(store: widget.store, chest: chest),
      ),
    );
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    if (open == null) return;
    setState(() {
      _locked = null;
      _news = open
          ? 'Sandık açıldı! ${Progress.chestGold} altın bizim, uçak da köye '
                'tohum getiriyor.'
          : 'Sandık kilitli kaldı. Yarın yeniden deneyelim!';
    });
  }

  void _visit() {
    GameAudio.instance.play(Sfx.tap);
    Navigator.of(context).pop(LandMapScreen.village);
  }

  Widget _place(
    Offset at,
    Size s,
    String name, {
    required VoidCallback onTap,
    IconData? icon,
    int stars = 0,
    int freed = 0,
    bool selected = false,
  }) {
    const width = 150.0;
    return Positioned(
      left: at.dx * s.width - width / 2,
      // The label sits under the castle.
      top: at.dy * s.height - 34,
      width: width,
      child: Semantics(
        button: true,
        selected: selected,
        label: stars > 0
            ? '$name, $stars yıldız'
            : freed > 0
            ? '$name, ${BattleRules.pathLength} bölgenin $freed tanesi serbest'
            : name,
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            // Never smaller than a fingertip.
            padding: icon == null
                ? const EdgeInsets.only(top: 44)
                : const EdgeInsets.symmetric(vertical: 14),
            child: AnimatedBuilder(
              animation: _clock,
              builder: (_, child) => Transform.scale(
                scale: selected ? 1.04 + _clock.value * .06 : 1,
                child: child,
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? Palette.lamp : const Color(0xE60D242B),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: icon != null
                          ? Palette.fog
                          : selected
                          ? Colors.white
                          : Palette.lamp,
                      width: 2,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 16, color: Palette.fog),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: selected ? Palette.ink : Palette.paper,
                          ),
                        ),
                        if (freed > 0)
                          Text(
                            '  $freed/${BattleRules.pathLength}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: selected ? Palette.ink : Palette.lamp,
                            ),
                          ),
                        for (var i = 0; i < stars; i++)
                          Icon(
                            Icons.star_rounded,
                            size: 17,
                            color: selected
                                ? const Color(0xFFA35400)
                                : Palette.lamp,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(int free) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 90),
          child: SingleChildScrollView(
            child: CrowSays(
              _news != null
                  ? _news!
                  : _locked != null
                  ? '$_locked çevresinde sis henüz çok yoğun Komutanım. Yol, '
                        '${_regions.contains(5) ? 'yedi' : 'dört'} kale '
                        'aydınlanınca açılacak.'
                  : free == _castleRegions.length
                  ? 'Sekiz kale de ışıl ışıl! İstediğimizde yeniden yarışırız.'
                  : '${castles[_index].name}: ${castles[_index].unit}. '
                        '${_gifts(_index)}',
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      SizedBox(
        width: 180,
        child: GameButton.text(
          _freed(_index) ? 'Yeniden savaş' : 'Yürüyelim!',
          onTap: _locked != null
              ? null
              : () => Navigator.of(context).pop(_index),
        ),
      ),
    ],
  );
}
