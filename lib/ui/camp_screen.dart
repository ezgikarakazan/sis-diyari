import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/fraction_castle.dart';
import '../domain/battle.dart';
import 'battle_screen.dart';
import 'battlefield.dart';
import 'game_widgets.dart';
import 'story_screen.dart';
import 'theme.dart';
import 'world.dart';

/// The last camp. Progress only lives in memory for now.
class CampScreen extends StatefulWidget {
  const CampScreen({super.key});

  @override
  State<CampScreen> createState() => _CampScreenState();
}

class _CampScreenState extends State<CampScreen> {
  int _gold = 0;
  int _army = BattleRules.startingArmy;
  int _secured = 0;
  int _bestStars = 0;

  @override
  void initState() {
    super.initState();
    GameAudio.instance.music(Music.camp);
  }

  Future<void> _march() async {
    final battle = Battle(
      castle: fractionCastle,
      gold: _gold,
      army: _army,
      securedRegions: _secured,
    );
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => BattleScreen(battle: battle)),
    );
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    setState(() {
      _gold = battle.gold;
      _army = battle.army;
      _secured = battle.securedRegions;
      if (battle.stars > _bestStars) _bestStars = battle.stars;
    });
  }

  void _replayStory() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) =>
          StoryScreen(onDone: () => Navigator.of(context).pop()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final freed = _bestStars > 0;
    return Scaffold(
      backgroundColor: Palette.deep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _scene(freed),
          SafeArea(
            minimum: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Align(alignment: Alignment.topLeft, child: _title()),
                ),
                SizedBox(width: 330, child: Center(child: _panel(freed))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _scene(bool freed) => LayoutBuilder(
    builder: (context, box) {
      const camera = .3;
      final view = WorldFrame(box.biggest, camera: camera);
      final light = freed ? 1.0 : .06;
      return World(
        light: light,
        fog: freed ? 0 : .5,
        camera: camera,
        lantern: freed ? 1 : 0,
        crowd: (seconds) => BattlefieldPainter(
          seconds: seconds,
          army: _army,
          foggies: 0,
          light: light,
          ground: .68,
        ),
        actors: [
          Placed(
            Actor.commander,
            foot: view.at(.42, .97),
            height: .70 * view.scale,
          ),
          Placed(
            Actor.crow,
            foot: view.at(.545, .97),
            height: .33 * view.scale,
            flip: true,
          ),
        ],
      );
    },
  );

  Widget _title() => const Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Sis Diyarı',
        style: TextStyle(
          fontSize: 50,
          height: 1.05,
          fontWeight: FontWeight.w800,
          color: Palette.lamp,
          shadows: _shadow,
        ),
      ),
      Text(
        '5. Diyar, Son Kamp',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          shadows: _shadow,
        ),
      ),
      SizedBox(height: 6),
      SoundButton(),
    ],
  );

  static const _shadow = [
    Shadow(color: Colors.black, blurRadius: 3, offset: Offset(0, 2)),
    Shadow(color: Color(0xAA000000), blurRadius: 18),
  ];

  Widget _panel(bool freed) => GamePanel(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CrowSays(
            freed
                ? 'Köprü kurtuldu Komutanım! Köylüler sizi hatırlıyor. Ben '
                      'de… sanırım.'
                : 'Köprüde nöbetçiler var Komutanım. Sayacaktım da… sayıları '
                      'unuttum.',
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  fractionCastle.name,
                  style: const TextStyle(
                    fontSize: 25,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (freed) Stars(count: _bestStars, size: 28),
            ],
          ),
          Text(
            '${fractionCastle.region}, ${fractionCastle.unit}',
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 8),
          Text(
            'Ordu: $_army asker    Altın: $_gold',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Palette.lamp,
            ),
          ),
          const SizedBox(height: 10),
          GameButton.text(
            freed ? 'Yeniden savaş' : 'Haritayı aç',
            onTap: _march,
          ),
          TextButton(
            onPressed: _replayStory,
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: const Text(
              'Hikâyeyi yeniden izle',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    ),
  );
}
