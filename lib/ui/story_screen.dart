import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../audio/voice.dart';
import '../domain/battle.dart';
import 'battlefield.dart';
import 'game_widgets.dart';
import 'theme.dart';
import 'world.dart';

/// One moment of the story. Light, fog and camera ease between moments.
class _Beat {
  const _Beat(
    this.text, {
    required this.light,
    required this.fog,
    required this.camera,
    this.lantern = 0,
    this.speaker,
    this.keeper = 0,
    this.foggies = 0,
    this.crow = 0,
    this.commander = 0,
    this.army = 0,
    this.sound,
  });

  final String text;
  final String? speaker;
  final double light, fog, camera, lantern;

  /// Played when the scene opens.
  final Sfx? sound;

  /// How present each character is in the scene, 0–1.
  final double keeper, foggies, crow, commander, army;

  static _Beat lerp(_Beat a, _Beat b, double t) {
    double mix(double x, double y) => lerpDouble(x, y, t)!;
    return _Beat(
      b.text,
      speaker: b.speaker,
      light: mix(a.light, b.light),
      fog: mix(a.fog, b.fog),
      camera: mix(a.camera, b.camera),
      lantern: mix(a.lantern, b.lantern),
      keeper: mix(a.keeper, b.keeper),
      foggies: mix(a.foggies, b.foggies),
      crow: mix(a.crow, b.crow),
      commander: mix(a.commander, b.commander),
      army: mix(a.army, b.army),
    );
  }
}

const _opening = [
  _Beat(
    'Bir zamanlar ülkenin her bölgesini büyük bir kandil aydınlatırdı.',
    light: .5,
    fog: 0,
    camera: .86,
    lantern: 1,
  ),
  _Beat(
    'Bir gece bütün kandiller söndü. Vadiye Unutkanlık Sisi çöktü.',
    light: 0,
    fog: 1,
    camera: .2,
    keeper: 1,
    sound: Sfx.darkness,
  ),
  _Beat(
    'Sise kapılan herkes en iyi bildiği şeyi unuttu. Köprü ustası ölçmeyi, '
    'haberci kelimeleri, kaptan yıldızları…',
    light: 0,
    fog: .9,
    camera: .45,
    foggies: 1,
  ),
  _Beat(
    'Komutanım, sonunda sizi buldum! Size bir mektup getirdim. Şey… mektubu '
    'nereye koymuştum?',
    speaker: 'Mürekkep',
    light: .04,
    fog: .5,
    camera: .62,
    crow: 1,
  ),
  _Beat(
    'Neyse, hatırladım: Geriye yalnız elinizdeki kandil kaldı. Son ışık size '
    'emanet, Komutanım.',
    speaker: 'Mürekkep',
    light: .08,
    fog: .35,
    camera: .8,
    crow: 1,
    commander: 1,
  ),
  _Beat(
    'Kampta on köylü kaldı. Hepsi arkanızda! Kurtardığımız her bölgede '
    'ordumuz büyüyecek.',
    speaker: 'Mürekkep',
    light: .14,
    fog: .3,
    camera: .3,
    crow: 1,
    commander: 1,
    army: 1,
    sound: Sfx.march,
  ),
];

const _ending = [
  _Beat(
    'Dört kalenin kandilleri birer birer yandı. Sis geri çekildi.',
    light: .55,
    fog: .3,
    camera: .8,
    lantern: 1,
    sound: Sfx.freed,
  ),
  _Beat(
    'Yapma Komutan! Ben sadece… kendi adımı arıyordum. Unutan ilk kişi '
    'bendim.',
    speaker: 'Unutturan',
    light: .6,
    fog: .35,
    camera: .3,
    keeper: 1,
  ),
  _Beat(
    'Öyleyse birlikte ararız. Unutmak ayıp değil. Yeniden öğreniriz!',
    speaker: 'Mürekkep',
    light: .8,
    fog: .1,
    camera: .45,
    crow: 1,
    commander: 1,
  ),
  _Beat(
    'Köprü ustası ölçtü, haberci mektubunu okudu. Herkes yanınızda, '
    'Komutanım!',
    speaker: 'Mürekkep',
    light: 1,
    fog: 0,
    camera: .3,
    lantern: 1,
    crow: 1,
    commander: 1,
    army: 1,
    sound: Sfx.victory,
  ),
  _Beat(
    'Ama ufukta hâlâ sis var. Işıkgöl, Kervanyolu ve Uzak Liman bizi '
    'bekliyor. Biraz dinlenin, sonra yola çıkarız!',
    speaker: 'Mürekkep',
    light: 1,
    fog: 0,
    camera: .7,
    lantern: 1,
    crow: 1,
    commander: 1,
    army: 1,
  ),
];

const _harbour = [
  _Beat(
    'Uzak Liman’ın feneri yandı. Işığın altında yosunlu, eski bir taş göründü.',
    light: .4,
    fog: .5,
    camera: .86,
    lantern: 1,
    sound: Sfx.freed,
  ),
  _Beat(
    'Bu taşı tanıyorum… Üstünde benim adım yazıyor: UNUT. Ama okuyunca '
    'içim hiç ısınmıyor.',
    speaker: 'Unutturan',
    light: .4,
    fog: .5,
    camera: .45,
    keeper: 1,
  ),
  _Beat(
    'Belki de yanlış okuyorsundur! Komutanım, taşa birlikte bakalım mı?',
    speaker: 'Mürekkep',
    light: .45,
    fog: .4,
    camera: .62,
    crow: 1,
    commander: 1,
  ),
];

const _farewell = [
  _Beat(
    'Umut… Benim adım Umut! Ben bu limanın fener bekçisiydim.',
    speaker: 'Umut',
    light: .85,
    fog: .1,
    camera: .3,
    keeper: 1,
    sound: Sfx.freed,
  ),
  _Beat(
    'Bir gece adımı unuttum. Sormaya utandım, sustum. Sustukça sis büyüdü, '
    'bütün diyarı kapladı.',
    speaker: 'Umut',
    light: .8,
    fog: .15,
    camera: .3,
    keeper: 1,
  ),
  _Beat(
    'Sormak ayıp değil ki! Ben mektubu nereye koyduğumu her gün sorarım. '
    'Bundan sonra feneri birlikte yakarız.',
    speaker: 'Mürekkep',
    light: .95,
    fog: 0,
    camera: .62,
    lantern: 1,
    keeper: 1,
    crow: 1,
    commander: 1,
  ),
  _Beat(
    'Sekiz kalenin sekiz kandili de yanıyor. Diyarda herkes biliyor: Unutan '
    'sorar, soran öğrenir.',
    light: 1,
    fog: 0,
    camera: .3,
    lantern: 1,
    keeper: 1,
    crow: 1,
    commander: 1,
    army: 1,
    sound: Sfx.victory,
  ),
];

/// A story told in pictures. The player sets the pace.
class StoryScreen extends StatefulWidget {
  /// The story that opens the game.
  const StoryScreen({required this.onDone, super.key})
    : _beats = _opening,
      _keeper = Actor.keeper,
      _lastLabel = 'Yola çık!',
      _soldiers = BattleRules.startingArmy;

  /// The end of the first chapter, once every castle is free.
  const StoryScreen.ending({required this.onDone, required int army, super.key})
    : _beats = _ending,
      _keeper = Actor.keeper,
      _lastLabel = 'Kampa dön',
      _soldiers = army;

  /// The Unutturan finds his name on a stone, once the last castle is free.
  const StoryScreen.harbour({
    required this.onDone,
    required int army,
    super.key,
  }) : _beats = _harbour,
       _keeper = Actor.keeper,
       _lastLabel = 'Taşa bak',
       _soldiers = army;

  /// The end of the story, when he knows his name again.
  const StoryScreen.farewell({
    required this.onDone,
    required int army,
    super.key,
  }) : _beats = _farewell,
       _keeper = Actor.umut,
       _lastLabel = 'Kampa dön',
       _soldiers = army;

  final List<_Beat> _beats;
  final String _lastLabel;

  /// How the Unutturan looks in this part.
  final Actor _keeper;
  final int _soldiers;

  final VoidCallback onDone;

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen>
    with SingleTickerProviderStateMixin {
  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
    value: 1,
  );
  List<_Beat> get _beats => widget._beats;
  var _index = 0;
  late _Beat _from = _beats.first;

  bool get _last => _index == _beats.length - 1;

  _Beat get _now => _Beat.lerp(
    _from,
    _beats[_index],
    Curves.easeInOutCubic.transform(_move.value),
  );

  final _voice = Voice.instance;

  /// Tells this moment of the story in the voice of whoever speaks. Somebody
  /// with a screen reader hears the text already.
  void _tell() {
    if (!_voice.available.value ||
        GameAudio.instance.muted.value ||
        MediaQuery.accessibleNavigationOf(context)) {
      return _voice.stop();
    }
    final beat = _beats[_index];
    _voice.speak(
      beat.text,
      role: switch (beat.speaker) {
        'Mürekkep' => Role.crow,
        'Unutturan' => Role.keeper,
        'Umut' => Role.umut,
        _ => Role.narrator,
      },
    );
  }

  void _next() {
    if (_last) return widget.onDone();
    setState(() {
      _from = _now;
      _index++;
    });
    if (_beats[_index].sound case final sound?) GameAudio.instance.play(sound);
    if (MediaQuery.disableAnimationsOf(context)) {
      _move.value = 1;
    } else {
      _move.forward(from: 0);
    }
    _tell();
  }

  @override
  void initState() {
    super.initState();
    GameAudio.instance.music(Music.camp);
    GameAudio.instance.muted.addListener(_tell);
    // The device may need a moment to find its voice.
    _voice.available.addListener(_tell);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _tell();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheWorld(context);
  }

  @override
  void dispose() {
    GameAudio.instance.muted.removeListener(_tell);
    _voice.available.removeListener(_tell);
    // By then the next part of the story may be speaking.
    final said = _beats[_index].text;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_voice.speaking.value == said) _voice.stop();
    });
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, box) => AnimatedBuilder(
            animation: _move,
            builder: (_, _) => _scene(_now, box.biggest),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x000D242B), Color(0xF20D242B)],
              stops: [.50, .80],
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: _words(_beats[_index]),
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SoundButton(),
                const SizedBox(width: 4),
                TextButton(
                  onPressed: widget.onDone,
                  style: TextButton.styleFrom(
                    foregroundColor: Palette.paper,
                    backgroundColor: Palette.deep.withValues(alpha: .55),
                    minimumSize: const Size(72, 48),
                  ),
                  child: const Text('Atla', style: TextStyle(fontSize: 17)),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _words(_Beat beat) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: SingleChildScrollView(
            reverse: true,
            child: AnimatedSwitcher(
              duration: pace(context, 700),
              // Do not show the new text before the old one is gone.
              switchInCurve: const Interval(.5, 1),
              switchOutCurve: const Interval(.5, 1),
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.bottomLeft,
                children: [...previous, ?current],
              ),
              child: Semantics(
                key: ValueKey(_index),
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (beat.speaker case final name?)
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 19,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: Palette.lamp,
                        ),
                      ),
                    Text(
                      beat.text,
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 190),
          child: GameButton.text(
            _last ? widget._lastLabel : 'Devam',
            onTap: _next,
          ),
        ),
      ],
    ),
  );

  Widget _scene(_Beat b, Size view) {
    final frame = WorldFrame(view, camera: b.camera);
    Offset at(double x, double y) => frame.at(x, y);
    final k = frame.scale;
    return World(
      light: b.light,
      fog: b.fog,
      camera: b.camera,
      lantern: b.lantern,
      crowd: b.army <= 0
          ? null
          : (seconds) => BattlefieldPainter(
              seconds: seconds,
              army: widget._soldiers,
              foggies: 0,
              light: b.light,
              enter: b.army,
              ground: .52,
            ),
      actors: [
        Placed(
          widget._keeper,
          // He makes room for the commander.
          foot: at(
            lerpDouble(.62, .87, b.commander)! + (1 - b.keeper) * .2,
            .76,
          ),
          height: .66 * k,
          opacity: b.keeper * .95,
        ),
        for (final (i, x, y, h) in const [
          (0, .28, .58, .24),
          (1, .74, .60, .28),
          (2, .50, .74, .42),
        ])
          Placed(
            Actor.foggy,
            foot: at(x, y + (1 - b.foggies) * .08),
            height: h * k,
            opacity: b.foggies,
            flip: i == 1,
            phase: i * 1.7,
          ),
        Placed(
          Actor.commander,
          foot: at(lerpDouble(.60 + (1 - b.commander) * .5, .46, b.army)!, .76),
          height: .64 * k,
          opacity: b.commander,
        ),
        Placed(
          Actor.crow,
          foot: at(
            // The crow makes room when the commander arrives.
            lerpDouble(
              lerpDouble(.5, .34, b.commander)! - (1 - b.crow) * .7,
              .66,
              b.army,
            )!,
            .75 - (1 - b.crow) * .3,
          ),
          height: lerpDouble(.56, .36, b.commander)! * k,
          opacity: b.crow,
          flip: b.army > .5,
        ),
      ],
    );
  }
}
