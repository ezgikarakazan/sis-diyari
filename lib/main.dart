import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'audio/device_audio.dart';
import 'audio/game_audio.dart';
import 'data/progress_store.dart';
import 'ui/camp_screen.dart';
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
  }

  @override
  void dispose() {
    _muted.removeListener(_rememberMute);
    super.dispose();
  }

  void _rememberMute() =>
      widget.store.update((now) => now.copyWith(muted: _muted.value));

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sis Diyarı',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    builder: (context, child) => _LandscapeOnly(child: child!),
    // The story plays by itself only the first time.
    home: widget.store.value.storySeen
        ? CampScreen(store: widget.store)
        : OpeningStory(store: widget.store),
  );
}

/// A browser cannot rotate the screen by itself, so the player is asked to.
class _LandscapeOnly extends StatelessWidget {
  const _LandscapeOnly({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final upright = size.height > size.width;
    return Stack(
      children: [
        ExcludeSemantics(excluding: upright, child: child),
        if (upright)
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
}
