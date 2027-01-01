import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'audio/device_audio.dart';
import 'audio/device_voice.dart';
import 'audio/game_audio.dart';
import 'audio/voice.dart';
import 'data/progress_store.dart';
import 'ui/camp_screen.dart';
import 'ui/commander_picture.dart';
import 'ui/grade_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final store = await DeviceProgressStore.open();
  final audio = DeviceAudio();
  audio.muted.value = store.value.muted;
  GameAudio.instance = audio;
  final voice = Voice.instance = DeviceVoice();
  voice.speaking.addListener(
    () => audio.lowerMusic(low: voice.speaking.value != null),
  );
  runApp(SisDiyariApp(store: store));
}

class SisDiyariApp extends StatefulWidget {
  const SisDiyariApp({required this.store, super.key});

  final ProgressStore store;

  @override
  State<SisDiyariApp> createState() => _SisDiyariAppState();
}

class _SisDiyariAppState extends State<SisDiyariApp> {
  final _muted = GameAudio.instance.muted;

  @override
  void initState() {
    super.initState();
    _muted.addListener(_rememberMute);
    widget.store.addListener(_dress);
    _dress();
  }

  @override
  void dispose() {
    _muted.removeListener(_rememberMute);
    widget.store.removeListener(_dress);
    super.dispose();
  }

  /// The commander wears the same in every scene.
  void _dress() => CommanderPicture.worn.value = widget.store.value.worn;

  void _rememberMute() =>
      widget.store.update((now) => now.copyWith(muted: _muted.value));

  final _navigator = GlobalKey<NavigatorState>();

  Widget _start() => widget.store.value.storySeen
      ? CampScreen(store: widget.store)
      : OpeningStory(store: widget.store);

  void _begin() => _navigator.currentState!.pushReplacement(
    MaterialPageRoute<void>(builder: (_) => _start()),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigator,
    title: 'Sis Diyarı',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    builder: (context, child) => _LandscapeOnly(child: child!),
    // The story plays by itself only the first time.
    home: widget.store.value.grade == null
        ? GradeScreen(store: widget.store, onDone: _begin)
        : _start(),
  );
}

/// The game is designed for a phone held sideways. Bigger windows show the same
/// picture larger, and tall ones get dark bars above and below.
class _LandscapeOnly extends StatelessWidget {
  const _LandscapeOnly({required this.child});

  final Widget child;

  static const _design = Size(844, 420);

  /// Narrower than this and upright, it must be a phone that can be turned.
  static const _phoneWidth = 560.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final window = media.size;
    final upright = window.height > window.width;
    if (upright && window.width < _phoneWidth) return _turn();

    final view = Size(window.width, min(window.height, window.width * .75));
    final scale = max(
      1.0,
      min(view.width / _design.width, view.height / _design.height),
    );
    if (scale == 1 && view == window) return child;
    return ColoredBox(
      color: Palette.deep,
      child: Center(
        child: SizedBox.fromSize(
          size: view,
          child: FittedBox(
            child: SizedBox.fromSize(
              size: view / scale,
              child: MediaQuery(
                data: media.copyWith(
                  size: view / scale,
                  padding: media.padding / scale,
                  viewPadding: media.viewPadding / scale,
                  devicePixelRatio: media.devicePixelRatio * scale,
                ),
                child: ClipRect(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A browser cannot rotate the screen by itself, so the player is asked to.
  Widget _turn() => Stack(
    children: [
      ExcludeSemantics(child: child),
      const Positioned.fill(
        child: Material(
          color: Palette.deep,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.screen_rotation_rounded,
                size: 72,
                color: Palette.lamp,
              ),
              SizedBox(height: 16),
              Text(
                'Komutanım, ekranı yan çevirelim!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
