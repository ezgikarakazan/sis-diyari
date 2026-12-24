import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/fraction_castle.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import '../domain/progress.dart';
import 'battle_screen.dart';
import 'battlefield.dart';
import 'game_widgets.dart';
import 'story_screen.dart';
import 'theme.dart';
import 'world.dart';

/// The story of a new game, followed by the camp.
class OpeningStory extends StatelessWidget {
  const OpeningStory({required this.store, super.key});

  final ProgressStore store;

  @override
  Widget build(BuildContext context) => StoryScreen(
    onDone: () {
      store.update((now) => now.copyWith(storySeen: true));
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => CampScreen(store: store)),
      );
    },
  );
}

/// The last camp, where the army gathers between battles.
class CampScreen extends StatefulWidget {
  const CampScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<CampScreen> createState() => _CampScreenState();
}

class _CampScreenState extends State<CampScreen> {
  Progress get _progress => widget.store.value;
  CastleProgress get _castle => _progress.castle(fractionCastle.id);

  @override
  void initState() {
    super.initState();
    GameAudio.instance.music(Music.camp);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Returning players skip the story, so its pictures are loaded here too.
    precacheWorld(context);
  }

  Future<void> _march() async {
    final battle = Battle(
      castle: fractionCastle,
      gold: _progress.gold,
      army: _progress.army,
      securedRegions: _castle.securedRegions,
    );
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BattleScreen(
          battle: battle,
          // Saved after every answer, so closing the app loses nothing.
          onChanged: () => widget.store.update((now) => now.withBattle(battle)),
        ),
      ),
    );
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    setState(() {});
  }

  Future<void> _restart() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Palette.night,
        title: const Text('Baştan başlayalım mı?'),
        content: const Text(
          'Ordun, altınların ve yıldızların silinir. Bu geri alınamaz.',
          style: TextStyle(fontSize: 17),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sil ve baştan başla'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: FilledButton.styleFrom(minimumSize: const Size(110, 48)),
            child: const Text('Vazgeç'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    widget.store.update((now) => now.restarted());
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OpeningStory(store: widget.store),
      ),
    );
  }

  void _replayStory() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) =>
          StoryScreen(onDone: () => Navigator.of(context).pop()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final freed = _castle.freed;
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
          army: _progress.army,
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
              if (freed) Stars(count: _castle.bestStars, size: 28),
            ],
          ),
          Text(
            '${fractionCastle.region}, ${fractionCastle.unit}',
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 8),
          Text(
            'Ordu: ${_progress.army} asker    Altın: ${_progress.gold}',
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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              _link('Hikâyeyi izle', _replayStory),
              _link('Baştan başla', _restart),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _link(String text, VoidCallback onTap) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(minimumSize: const Size(120, 48)),
    child: Text(text, style: const TextStyle(fontSize: 16)),
  );
}
