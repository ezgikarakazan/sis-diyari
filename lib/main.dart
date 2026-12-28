import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'audio/device_audio.dart';
import 'audio/game_audio.dart';
import 'ui/camp_screen.dart';
import 'ui/story_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  GameAudio.instance = DeviceAudio();
  runApp(const SisDiyariApp());
}

class SisDiyariApp extends StatelessWidget {
  const SisDiyariApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sis Diyarı',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    builder: (context, child) => _LandscapeOnly(child: child!),
    home: Builder(
      builder: (context) => StoryScreen(
        onDone: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const CampScreen()),
        ),
      ),
    ),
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
