import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/castles.dart';
import '../content/village_unlocks.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import '../domain/progress.dart';
import '../domain/question.dart';
import '../domain/rank.dart';
import '../domain/week_quest.dart';
import 'battle_screen.dart';
import 'battlefield.dart';
import 'game_widgets.dart';
import 'grade_screen.dart';
import 'land_map_screen.dart';
import 'medal_screen.dart';
import 'quest_screen.dart';
import 'report_screen.dart';
import 'name_screen.dart';
import 'story_screen.dart';
import 'theme.dart';
import 'village_screen.dart';
import 'wardrobe_screen.dart';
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
  int get _grade => _progress.grade!;
  List<Castle> get castles => openCastles(_progress);
  CastleProgress get _record => _progress.castle(_castle.id);
  Castle get _castle => castles[_index];

  /// The castle on show. Starts with the first one still under fog.
  late int _index = _firstFoggy(0);

  /// Looks from [start] onwards; stays there when every castle is free.
  int _firstFoggy(int start) {
    for (var i = 0; i < castles.length; i++) {
      final index = (start + i) % castles.length;
      if (!_progress.castle(castles[index].id).freed) return index;
    }
    return start;
  }

  void _browse(int by) => setState(() {
    GameAudio.instance.play(Sfx.tap);
    _index = (_index + by) % castles.length;
  });

  @override
  void initState() {
    super.initState();
    GameAudio.instance.music(Music.camp);
    WidgetsBinding.instance.addPostFrameCallback((_) => _newSchoolYear());
  }

  /// Moves the player up when a school year has passed. Only the date on the
  /// device is needed for it.
  Future<void> _newSchoolYear() async {
    if (!mounted) return;
    final today = widget.store.today();
    final before = _grade;
    final next = _progress.gradeOn(today);
    if (next == before) {
      // Games from before this was kept start counting now.
      if (_progress.gradeSince == null) {
        widget.store.update((now) => now.inGrade(before, today));
      }
      return;
    }
    widget.store.update((now) => now.inGrade(next, today));
    setState(() => _index = _firstFoggy(0));
    GameAudio.instance.play(Sfx.freed);
    final wrong = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: SizedBox(
          width: 460,
          child: GamePanel(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Artık $next. sınıfsın!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 30,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Palette.lamp,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CrowSays(
                    'Okul yılı bitti Komutanım. Önünde yepyeni kaleler var! '
                    '$before. sınıfta kazandıkların da duruyor.',
                  ),
                  const SizedBox(height: 10),
                  GameButton.text(
                    'Yeni diyara!',
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(88, 48),
                    ),
                    child: const Text(
                      'Sınıfım bu değil',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (wrong == true && mounted) await _changeGrade();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Returning players skip the story, so its pictures are loaded here too.
    precacheWorld(context);
  }

  Future<void> _march() async {
    final battle = _progress.startBattle(_castle, widget.store.today());
    final rank = _progress.rank;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BattleScreen(
          battle: battle,
          // Saved after every answer, so closing the app loses nothing.
          onChanged: (result) => widget.store.update(
            (now) => now.afterAnswer(battle, result, widget.store.today()),
          ),
        ),
      ),
    );
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    setState(() {
      // A victory leads on to the next foggy castle.
      if (battle.phase == BattlePhase.won) _index = _firstFoggy(_index);
    });
    if (_progress.rank != rank) await _promote(_progress.rank);
    if (mounted) _endChapter();
  }

  /// The chapters of this school year that are over, 0 to 2.
  int get _chapters => _progress.castle(harbourOf(_grade).id).freed
      ? 2
      : firstChapterDone(_progress)
      ? 1
      : 0;

  /// Each ending plays once by itself, after the last castle of its chapter.
  Future<void> _endChapter() async {
    final ending = _chapters == 2 ? _grade + Progress.secondEnding : _grade;
    if (_chapters == 0 || _progress.endingsSeen.contains(ending)) return;
    await _playEnding();
    // Closing the game in the middle brings the story back.
    widget.store.update(
      (now) => now.copyWith(endingsSeen: {...now.endingsSeen, ending}),
    );
    if (mounted) setState(() {});
  }

  Future<void> _playEnding() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) {
          void leave() => Navigator.of(context).pop();
          return _chapters == 2
              ? NameScreen(army: _progress.army, onDone: leave)
              : StoryScreen.ending(army: _progress.army, onDone: leave);
        },
      ),
    );
    if (mounted) GameAudio.instance.music(Music.camp);
  }

  Future<void> _openLand() async {
    final index = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => LandMapScreen(store: widget.store, selected: _index),
      ),
    );
    if (index == null || !mounted) return;
    if (index == LandMapScreen.village) return _openVillage();
    setState(() => _index = index);
    await _march();
  }

  Future<void> _openVillage() async {
    final castle = await Navigator.of(context).push<int>(
      MaterialPageRoute(builder: (_) => VillageScreen(store: widget.store)),
    );
    if (!mounted) return;
    setState(() => _index = castle ?? _index);
    if (castle != null) await _openLand();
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

  void _replayStory() => _chapters > 0 ? _playEnding() : _replayOpening();

  void _replayOpening() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) =>
          StoryScreen(onDone: () => Navigator.of(context).pop()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final freed = _record.freed;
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
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: SingleChildScrollView(child: _title()),
                  ),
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
          if (_progress.companion case final companion?)
            Placed(
              Actor.of(companion),
              foot: view.at(.335, .985),
              height: .27 * view.scale,
              phase: 1.3,
            ),
        ],
      );
    },
  );

  Widget _title() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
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
        '$_grade. Diyar, Son Kamp',
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          shadows: _shadow,
        ),
      ),
      const SizedBox(height: 4),
      _rank(),
      const SizedBox(height: 8),
      _place(Icons.map_rounded, 'Diyar haritası', _openLand),
      const SizedBox(height: 6),
      _place(Icons.cottage_rounded, 'Köyüm', _openVillage, news: _villageNews),
      const SizedBox(height: 6),
      _place(Icons.flag_rounded, 'Görevler', _openQuests, news: _questNews),
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const SoundButton(),
          _round(Icons.checkroom_rounded, 'Komutanı giydir', _openWardrobe),
          Badge(
            isLabelVisible: _progress.newMedals.isNotEmpty,
            smallSize: 14,
            backgroundColor: Palette.brick,
            child: _round(
              Icons.workspace_premium_rounded,
              'Rozet defteri',
              _openMedals,
            ),
          ),
          SizedBox(
            width: 84,
            child: GameButton(
              onTap: _changeGrade,
              color: const Color(0xFFE9D8AE),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$_grade. sınıf',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _rank() {
    final rank = _progress.rank;
    final next = rank.next;
    final left = next == null ? 0 : next.regions - _progress.regionsFreed;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 2, 12, 2),
      decoration: BoxDecoration(
        color: const Color(0xD90D242B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Palette.lamp, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.military_tech_rounded,
            size: 24,
            color: Palette.lamp,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              next == null
                  ? 'Rütben: ${rank.label}'
                  : '${rank.label}, $left bölge sonra ${next.label}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _promote(Rank rank) async {
    GameAudio.instance.play(Sfx.freed);
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: SizedBox(
          width: 420,
          child: GamePanel(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.military_tech_rounded,
                    size: 84,
                    color: Palette.lamp,
                  ),
                  const Text(
                    'Rütben yükseldi!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    rank.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 38,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Palette.lamp,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GameButton.text(
                    'Emret Komutanım!',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _round(IconData icon, String tooltip, VoidCallback onTap) =>
      IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xD90D242B),
          foregroundColor: Palette.lamp,
          side: const BorderSide(color: Color(0x66FFC145), width: 1.5),
          minimumSize: const Size(48, 48),
        ),
        icon: Icon(icon),
      );

  Future<void> _open(Widget screen) async {
    GameAudio.instance.play(Sfx.tap);
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => screen));
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    setState(() {});
  }

  Future<void> _openQuests() => _open(QuestScreen(store: widget.store));

  /// A prize that waits, or a quest that has not been looked at.
  bool get _questNews {
    final week = _progress.week;
    return week == null ||
        week.number != WeekQuest.numberOf(widget.store.today()) ||
        !week.claimed && week.isDone(_progress);
  }

  Future<void> _openWardrobe() => _open(WardrobeScreen(store: widget.store));
  Future<void> _openMedals() => _open(MedalScreen(store: widget.store));

  Future<void> _openReport() async {
    if (!await ParentGate.pass(context) || !mounted) return;
    await _open(ReportScreen(store: widget.store));
  }

  Future<void> _changeGrade() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => GradeScreen(
          store: widget.store,
          onDone: () => Navigator.of(context).pop(),
        ),
      ),
    );
    if (mounted) setState(() => _index = _firstFoggy(0));
  }

  /// Something to do in the village: a crate to open, a plant to pick, a meal to
  /// serve, a building to build or a page to clear.
  bool get _villageNews =>
      _progress.farm.crates > 0 ||
      _progress.farm.beds.any(
        (plant) => plant?.isRipe(widget.store.seconds()) ?? false,
      ) ||
      _progress.canServe ||
      Building.values.any(
        (b) => _progress.canBuild(b) && isOpen(_progress, b),
      ) ||
      _progress.buildings.contains(Building.library) &&
          _progress.pages.any((page) => page.due <= widget.store.today());

  Widget _place(
    IconData icon,
    String text,
    VoidCallback onTap, {
    bool news = false,
  }) => SizedBox(
    width: 178,
    child: Badge(
      isLabelVisible: news,
      smallSize: 15,
      backgroundColor: Palette.brick,
      child: GameButton(
        onTap: onTap,
        color: const Color(0xFF2F7F86),
        ink: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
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
          CrowSays(freed ? _castle.after : _castle.before),
          const SizedBox(height: 8),
          Row(
            children: [
              _arrow(Icons.chevron_left_rounded, 'Önceki kale', -1),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      _castle.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${_castle.region}\n${_castle.unit}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, height: 1.25),
                    ),
                    if (freed) Stars(count: _record.bestStars, size: 24),
                  ],
                ),
              ),
              _arrow(Icons.chevron_right_rounded, 'Sonraki kale', 1),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Ordu: ${_progress.army} asker    Altın: ${_progress.gold}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Palette.lamp,
            ),
          ),
          const SizedBox(height: 10),
          GameButton.text(
            _record.siege.started
                ? 'Kuşatmaya devam'
                : freed
                ? 'Yeniden savaş'
                : 'Haritayı aç',
            onTap: _march,
          ),
          Wrap(
            alignment: WrapAlignment.spaceAround,
            children: [
              _link('Hikâyeyi izle', _replayStory),
              _link('Baştan başla', _restart),
              _link('Veliler için', _openReport),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _arrow(IconData icon, String tooltip, int by) => IconButton(
    tooltip: tooltip,
    iconSize: 34,
    color: Palette.lamp,
    onPressed: () => _browse(by),
    icon: Icon(icon),
  );

  Widget _link(String text, VoidCallback onTap) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      minimumSize: const Size(88, 48),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    ),
    child: Text(text, style: const TextStyle(fontSize: 15)),
  );
}
