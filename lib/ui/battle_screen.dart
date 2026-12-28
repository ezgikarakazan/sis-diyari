import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../domain/battle.dart';
import '../domain/question.dart';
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

  var _from = 0.0;
  var _to = 0.0;
  var _duel = false;
  late int _armyShown = _battle.army;
  String _news = 'Hangi bölgeye yürüyelim? Zor soru daha çok bölge kurtarır!';

  /// No choices while the army marches, and no early peek at the result.
  var _marching = false;
  double get _position =>
      _from + (_to - _from) * Curves.easeInOut.transform(_march.value);

  /// Plays once whenever the army enters a new region.
  var _entered = 0;

  @override
  void initState() {
    super.initState();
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

  void _choose(Difficulty difficulty) => setState(() {
    _battle.choose(difficulty);
    _duel = true;
    GameAudio.instance.music(Music.question);
  });

  void _openGate() => setState(() {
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
      final learned = _battle.learnedTopic;
      _news = learned != null
          ? 'Bu konuyu artık biliyorsun: $learned. Kaybettiğin altınlar geri '
                'geldi!'
          : _battle.atGate
          ? 'Kale kapısına vardık!$recruits Kapının ardından bir '
                'fısıltı geliyor…'
          : '${gained.round()} bölge aydınlandı!$recruits Sıradaki neresi?';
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
    _battle.continueAfterSolution();
    GameAudio.instance.music(Music.map);
    _duel = false;
    _news = _battle.atGate
        ? 'Kapı açılmadı. Yeni bir bilmece dinleyelim!'
        : 'Bu konu birazdan yeniden karşımıza çıkacak, o zaman hazırız!';
  });

  /// Each selectable region with the easiest difficulty that wins it.
  Map<int, Difficulty> get _targets {
    if (_battle.phase != BattlePhase.choosing || _marching) return {};
    final result = <int, Difficulty>{};
    for (final d in Difficulty.values) {
      final region = _battle.steps + d.steps;
      if (region <= BattleRules.pathLength) result[region] = d;
    }
    return result;
  }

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
                  key: ObjectKey(_battle.question),
                  battle: _battle,
                  onAnswered: widget.onChanged,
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
    final targets = _targets;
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
                if (_battle.atGate && choosing) ConquestMap.gate: '?',
                for (final MapEntry(key: r, value: d) in targets.entries)
                  r: '+${d.steps}',
              },
              onTarget: (region) {
                if (targets[region] case final d?) {
                  _choose(d);
                } else if (region == ConquestMap.gate) {
                  _openGate();
                }
              },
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
        'Kapıdaki bilmeceyi dinle',
        onTap: _marching ? null : _openGate,
      )
    else
      for (final d in Difficulty.values) ...[
        if (d != Difficulty.easy) const SizedBox(height: 6),
        _DifficultyCard(
          difficulty: d,
          onTap: _marching ? null : () => _choose(d),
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
      'Kalkanlarımız bitti Komutanım. Kampta biraz dinlenip yeniden deneriz. '
      'Altınların sende kalıyor!',
    ),
    ..._foggyPages(),
    const SizedBox(height: 14),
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

class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({required this.difficulty, required this.onTap});

  final Difficulty difficulty;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GameButton(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    color: switch (difficulty) {
      Difficulty.easy => const Color(0xFF7CC576),
      Difficulty.medium => Palette.lamp,
      Difficulty.hard => const Color(0xFFF08A5D),
    },
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        SizedBox(
          width: 122,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Text(
                  difficulty.label,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                for (var i = 0; i < difficulty.steps; i++)
                  const Icon(Icons.flag_rounded, size: 20, color: Palette.ink),
              ],
            ),
          ),
        ),
        Text(
          '${difficulty.steps} bölge, ${difficulty.gold} altın',
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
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
                      size: 26,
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
