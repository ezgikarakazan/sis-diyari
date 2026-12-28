import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/castles.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import '../domain/progress.dart';
import '../domain/question.dart';
import 'duel_view.dart';
import 'game_widgets.dart';
import 'theme.dart';
import 'world.dart';

/// Where gold becomes buildings, and missed topics can be cleared.
class TownScreen extends StatefulWidget {
  const TownScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<TownScreen> createState() => _TownScreenState();
}

class _TownScreenState extends State<TownScreen> {
  String _news = 'Altınlarla şehrimizi büyütelim Komutanım!';

  Progress get _progress => widget.store.value;

  void _build(Building building) => setState(() {
    widget.store.update((now) => now.build(building));
    GameAudio.instance
      ..play(Sfx.coins)
      ..play(Sfx.freed);
    _news = switch (building) {
      Building.library => 'Kütüphanemiz açıldı! Sisli sayfaları burada okuruz.',
      Building.barracks => 'Kışla hazır! Okçu ve Kalkancı artık yanımızda.',
    };
  });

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

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: Stack(
      fit: StackFit.expand,
      children: [
        const World(light: .8, camera: 1, lantern: 1),
        const ColoredBox(color: Color(0x550D242B)),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Column(
            children: [
              Row(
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 90),
                      child: SingleChildScrollView(child: CrowSays(_news)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_progress.gold} altın',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: Palette.lamp,
                      shadows: [Shadow(blurRadius: 6)],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Row(
                  children: [
                    for (final building in Building.values) ...[
                      if (building != Building.values.first)
                        const SizedBox(width: 12),
                      Expanded(child: _card(building)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _card(Building building) {
    final built = _progress.buildings.contains(building);
    final missing = building.price - _progress.gold;
    return GamePanel(
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: AnimatedOpacity(
              duration: pace(context, 600),
              opacity: built ? 1 : .45,
              child: Image.asset(
                'assets/images/${building.name}.webp',
                excludeFromSemantics: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      building.label,
                      style: const TextStyle(
                        fontSize: 23,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: Palette.lamp,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (built)
                      ...switch (building) {
                        Building.library => _pages(),
                        Building.barracks => _units(),
                      }
                    else ...[
                      Text(
                        building.purpose,
                        style: const TextStyle(fontSize: 15.5, height: 1.3),
                      ),
                      const SizedBox(height: 10),
                      GameButton.text(
                        '${building.price} altına kur',
                        sound: null,
                        onTap: _progress.canBuild(building)
                            ? () => _build(building)
                            : null,
                      ),
                      if (missing > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '$missing altın daha gerek.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _units() => [
    for (final unit in Unit.values)
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          '${unit.label}: ${unit.power}.',
          style: const TextStyle(fontSize: 16, height: 1.3),
        ),
      ),
    const Text(
      'Her bölgede birer kez çağırabilirsin.',
      style: TextStyle(fontSize: 15, height: 1.3, color: Palette.fog),
    ),
  ];

  List<Widget> _pages() {
    final today = widget.store.today();
    final pages = [..._progress.pages]..sort((a, b) => a.due - b.due);
    if (pages.isEmpty) {
      return const [
        Text(
          'Sisli sayfa yok. Bilemediğin bir konu olursa burada seni bekler.',
          style: TextStyle(fontSize: 16, height: 1.3),
        ),
      ];
    }
    return [
      for (final page in pages)
        if (castleById(page.castleId) != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: GameButton(
              onTap: page.due <= today ? () => _practice(page) : null,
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

/// One question on a foggy page. Pops with true when the topic is learned,
/// false when it was answered, and null when it was missed.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({required this.store, required this.page, super.key});

  final ProgressStore store;
  final FoggyPage page;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final Battle battle = widget.store.value.startPractice(
    castleById(widget.page.castleId)!,
    widget.page,
  )..choose(Difficulty.easy);

  @override
  void initState() {
    super.initState();
    GameAudio.instance.music(Music.question);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: DuelView(
      battle: battle,
      practice: true,
      onAnswered: (result) => widget.store.update(
        (now) => now.afterAnswer(
          battle,
          result,
          widget.store.today(),
          practice: true,
        ),
      ),
      onWon: () => Navigator.of(context).pop(battle.learnedTopic != null),
      onContinue: () => Navigator.of(context).pop(),
    ),
  );
}
