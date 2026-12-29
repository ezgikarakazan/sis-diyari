import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'village_widgets.dart';

/// The frame of the quieter screens: a title, a way back and a dark ground.
class SideScreen extends StatelessWidget {
  const SideScreen({
    required this.title,
    required this.child,
    this.gold,
    this.back = 'Kampa dön',
    super.key,
  });

  final String title;
  final int? gold;
  final String back;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -.4),
          radius: 1.2,
          colors: [Color(0xFF28616B), Palette.deep],
        ),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: back,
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
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 28,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: Palette.lamp,
                    ),
                  ),
                ),
                if (gold case final gold?)
                  CountChip(Icons.paid_rounded, gold, 'altın'),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(child: child),
          ],
        ),
      ),
    ),
  );
}
