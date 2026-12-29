import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/village_unlocks.dart';
import '../domain/battle.dart';
import 'conquest_map.dart';
import 'duel_view.dart';
import 'game_widgets.dart';
import 'maps/maps.dart';
import 'theme.dart';

/// The whole battle: pick a target on the map, answer in the duel, then
/// return to the map to free the regions that were won.
class BattleScreen extends StatefulWidget {
  const BattleScreen({required this.battle, this.onChanged, super.key});

  final Battle battle;

  /// Called after every answer.
  final ValueChanged<AnswerResult>? onChanged;

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen>
    with TickerProviderStateMixin {
  late final _march = AnimationController(vsync: this);
  late final _party = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  Battle get _battle => widget.battle;

  late double _from = _battle.steps.toDouble();
  late double _to = _from;
  var _duel = false;
  late int _armyShown = _battle.army;
  late String _news = _battle.guardianLeft < _battle.guardian
      ? 'Muhafızın sisi hâlâ dağınık. Kaldığımız yerden vuralım!'
      : _battle.steps == 0
      ? 'Her bölgeyi bir sis muhafızı tutuyor. Onu yenersek bölge bizim!'
      : 'Kurtardığımız topraklar yerinde duruyor. Sıradaki muhafız bizi '
            'bekliyor!';

  /// No choices while the army marches, and no early peek at the result.
  var _marching = false;
  double get _position =>
      _from + (_to - _from) * Curves.easeInOut.transform(_march.value);

  /// Plays once whenever the army enters a new region.
  late int _entered;

  @override
  void initState() {
    super.initState();
    _entered = _battle.steps;
    GameAudio.instance.music(Music.map);
    _march.addListener(() {
      if (!_marching) return;
      final region = _position.ceil();
      if (region > _entered) {
        _entered = region;
        GameAudio.instance
          ..play(Sfx.march)
          ..play(Sfx.region);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    castleMaps[_battle.castle.map]!.precache(context);
  }

  @override
  void dispose() {
    _march.dispose();
    _party.dispose();
    super.dispose();
  }

  void _fight() => setState(() {
    _tries++;
    _duel = true;
    GameAudio.instance.music(Music.question);
  });

  /// Counts fights and riddles, so each gets a view of its own.
  var _tries = 0;

  void _openGate() => setState(() {
    _tries++;
    _battle.openGate();
    _duel = true;
    GameAudio.instance.music(Music.question);
  });

  Future<void> _celebrate() async {
    final won = _battle.phase == BattlePhase.won;
    final target = won ? ConquestMap.gate.toDouble() : _battle.steps.toDouble();
    final gained = target - _to;
    final joined = _battle.army - _armyShown;
    GameAudio.instance
      ..music(won ? null : Music.map)
      ..play(Sfx.coins);
    final still = MediaQuery.disableAnimationsOf(context);
    setState(() {
      _duel = false;
      _marching = !still;
      _march.value = 0;
      _from = _to;
      _to = target;
      _armyShown = _battle.army;
      final recruits = joined > 0 ? ' $joined köylü orduya katıldı!' : '';
      // Only regions freed for the first time open something in the village.
      final gifts = [
        if (joined > 0)
          for (final (regions, name) in giftsOf(_battle.castle))
            if (regions == _battle.steps) name,
      ];
      final gift = gifts.isEmpty
          ? ''
          : ' Köyünde yeni bir yer açıldı: ${gifts.join(', ')}!';
      final learned = _battle.learnedTopic;
      _news = learned != null
          ? 'Bu konuyu artık biliyorsun: $learned. Kaybettiğin altınlar geri '
                'geldi!'
          : _battle.atGate
          ? 'Kale kapısına vardık!$recruits Ama önünde koca '
                'bir Sis Devi bekliyor…'
          : 'Muhafız dağıldı, bölge aydınlandı!$recruits$gift';
    });
    if (still) {
      setState(() => _march.value = 1);
      return;
    }
    _march.duration = Duration(
      milliseconds: 500 + 850 * max(1, gained.round()),
    );
    // Show the map first, then start the march.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    await _march.forward().orCancel.catchError((_) {});
    if (!mounted) return;
    setState(() => _marching = false);
    if (!won) return;
    GameAudio.instance.play(Sfx.freed);
    _party.forward(from: 0);
  }

  void _afterSolution() => setState(() {
    if (_battle.phase == BattlePhase.solution) {
      _battle.continueAfterSolution();
    }
    GameAudio.instance.music(Music.map);
    _duel = false;
    _news = _battle.atGate
        ? 'Dev yerinden kıpırdamadı. Yeni bir bilmece dinleyelim!'
        : 'Muhafız bizi geri püskürttü.';
  });

  void _regroup() => setState(() {
    _battle.regroup();
    _news = 'Kalkanlar onarıldı. Bu kez onu yeneceğiz!';
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: pace(context, 350),
          child: _duel
              ? DuelView(
                  key: ValueKey(_tries),
                  battle: _battle,
                  onAnswered: (result) {
                    widget.onChanged?.call(result);
                    // Shields and gold are shown above the fight.
                    setState(() {});
                  },
                  onUnitCalled: () => setState(() {}),
                  onWon: _celebrate,
                  onContinue: _afterSolution,
                )
              : _mapView(),
        ),
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _party,
            builder: (_, _) => CustomPaint(
              painter: Confetti(_party.value),
              size: Size.infinite,
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: _TopBar(battle: _battle, army: _armyShown),
          ),
        ),
      ],
    ),
  );

  Widget _mapView() {
    final choosing = _battle.phase == BattlePhase.choosing && !_marching;
    return SizedBox.expand(
      key: const ValueKey('map'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _march,
            builder: (_, _) => ConquestMap(
              map: castleMaps[_battle.castle.map]!,
              position: _position,
              army: _armyShown,
              rightInset: _panelWidth,
              targets: {
                if (choosing)
                  _battle.atGate ? ConquestMap.gate : _battle.steps + 1:
                      _battle.atGate ? 'Dev' : 'Savaş',
              },
              onTarget: (_) => _battle.atGate ? _openGate() : _fight(),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(10),
            child: Align(
              alignment: Alignment.bottomRight,
              child: AnimatedSlide(
                duration: pace(context, 350),
                curve: Curves.easeOutCubic,
                offset: Offset(_marching ? 1.2 : 0, 0),
                child: Padding(
                  // Leave room for the counters at the top.
                  padding: const EdgeInsets.only(top: 54),
                  child: SizedBox(
                    width: _panelWidth - 14,
                    child: GamePanel(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: switch (_battle.phase) {
                            BattlePhase.won => _won(),
                            BattlePhase.lost => _lost(),
                            _ => _choosing(),
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const _panelWidth = 322.0;

  List<Widget> _choosing() => [
    CrowSays(_news),
    const SizedBox(height: 10),
    if (_battle.atGate)
      GameButton.text(
        _battle.guardianLeft < _battle.guardian
            ? 'Savaşa devam'
            : 'Devin karşısına çık',
        onTap: _marching ? null : _openGate,
      )
    else ...[
      Text(
        'Bölge ${_battle.steps + 1} / ${BattleRules.pathLength}',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: Palette.lamp,
        ),
      ),
      const SizedBox(height: 6),
      GameButton.text(
        _battle.guardianLeft < _battle.guardian
            ? 'Savaşa devam'
            : 'Muhafızla savaş',
        onTap: _marching ? null : _fight,
      ),
    ],
  ];

  List<Widget> _won() => [
    Text(
      '${_battle.castle.name} kurtuldu!',
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 25,
        height: 1.15,
        fontWeight: FontWeight.w800,
        color: Palette.lamp,
      ),
    ),
    Center(child: Stars(count: _battle.stars, size: 50)),
    const SizedBox(height: 4),
    Text(
      '${_battle.castle.villagers} köylü hafızasını geri kazandı, '
      '${_battle.goldChange} altın kazandın.',
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 18, height: 1.35),
    ),
    ..._foggyPages(),
    const SizedBox(height: 14),
    _campButton(),
  ];

  List<Widget> _lost() => [
    const CrowSays(
      'Kalkanlarımız bitti, geri çekildik Komutanım. Kurtardığımız bölgeler '
      've altınlar bizde kaldı!',
    ),
    ..._foggyPages(),
    const SizedBox(height: 14),
    GameButton.text('Yeniden dene', onTap: _regroup),
    const SizedBox(height: 8),
    _campButton(),
  ];

  List<Widget> _foggyPages() => [
    if (_battle.foggyTopics.isNotEmpty) ...[
      const SizedBox(height: 10),
      Text(
        'Tekrar bakılacak: ${_battle.foggyTopics.join(', ')}',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 17, height: 1.35),
      ),
    ],
  ];

  Widget _campButton() =>
      GameButton.text('Kampa dön', onTap: () => Navigator.of(context).pop());
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.battle, required this.army});

  final Battle battle;

  /// New soldiers are only counted once we are back on the map.
  final int army;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: Row(
      children: [
        _chip(
          padding: EdgeInsets.zero,
          child: IconButton(
            tooltip: 'Kampa dön',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        const SizedBox(width: 8),
        _chip(
          child: Semantics(
            label: '${battle.shields} kalkan',
            child: Row(
              children: [
                for (
                  var i = 0;
                  i < max(BattleRules.startingShields, battle.shields);
                  i++
                )
                  AnimatedScale(
                    duration: pace(context, 500),
                    curve: Curves.easeOutBack,
                    scale: i < battle.shields ? 1 : .8,
                    child: Icon(
                      i < battle.shields
                          ? Icons.shield_rounded
                          : Icons.shield_outlined,
                      // An extra shield must not push the row into the question.
                      size: battle.shields > BattleRules.startingShields
                          ? 21
                          : 26,
                      color: i < battle.shields ? Palette.lamp : Palette.fog,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        const SoundButton(),
        const SizedBox(width: 8),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              children: [
                _count(context, army, 'asker'),
                const SizedBox(width: 8),
                _count(context, battle.gold, 'altın'),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _count(BuildContext context, int value, String unit) => _chip(
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value.toDouble()),
      duration: pace(context, 1200),
      builder: (_, shown, _) => Text(
        '${shown.round()} $unit',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Palette.lamp,
        ),
      ),
    ),
  );

  Widget _chip({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 14),
  }) => Container(
    constraints: const BoxConstraints(minHeight: 44),
    padding: padding,
    decoration: BoxDecoration(
      color: const Color(0xD90D242B),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0x66FFC145), width: 1.5),
    ),
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}
