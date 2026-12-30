import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/progress.dart';
import 'game_widgets.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// Where things are in the picture of a room, whatever the screen cuts off.
class RoomSpace {
  RoomSpace(this.screen, double align) {
    const ratio = 1600 / 893;
    final wide = screen.width / screen.height > ratio;
    size = wide
        ? Size(screen.width, screen.width / ratio)
        : Size(screen.height * ratio, screen.height);
    origin = Offset(
      (screen.width - size.width) / 2,
      (screen.height - size.height) * (align + 1) / 2,
    );
  }

  final Size screen;
  late final Size size;
  late final Offset origin;

  /// A point of the picture, both parts from 0 to 1.
  Offset at(double x, double y) =>
      origin + Offset(x * size.width, y * size.height);

  /// A box around a point, with its sides as parts of the picture's height.
  Rect box(double x, double y, double width, double height) => Rect.fromCenter(
    center: at(x, y),
    width: width * size.height,
    height: height * size.height,
  );
}

/// The inside of a building, with a way back, advice and what is counted.
class Room extends StatelessWidget {
  const Room({
    required this.building,
    required this.advice,
    required this.children,
    this.align = 0,
    this.back = 'Köye dön',
    this.onBack,
    this.gold,
    this.bottom,
    super.key,
  });

  final Building building;
  final String? advice;

  /// What is in the room, placed over the picture.
  final List<Widget> Function(RoomSpace space) children;

  /// Which part stays when the screen is wider than the picture: −1 is the
  /// ceiling, 1 the floor.
  final double align;
  final String back;
  final VoidCallback? onBack;
  final int? gold;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: LayoutBuilder(
      builder: (_, box) => Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/room_${building.name}.webp',
            fit: BoxFit.cover,
            alignment: Alignment(0, align),
            excludeFromSemantics: true,
          ),
          ...children(RoomSpace(box.biggest, align)),
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      tooltip: back,
                      onPressed: onBack ?? () => Navigator.of(context).pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xD90D242B),
                        foregroundColor: Palette.paper,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: advice == null
                          ? const SizedBox()
                          : Align(
                              alignment: Alignment.topLeft,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: 640,
                                  maxHeight: max(56, box.maxHeight * .34),
                                ),
                                child: SingleChildScrollView(
                                  child: CrowSays(advice!),
                                ),
                              ),
                            ),
                    ),
                    if (gold case final gold?) ...[
                      const SizedBox(width: 10),
                      CountChip(Icons.monetization_on_rounded, gold, 'altın'),
                    ],
                  ],
                ),
                const Spacer(),
                ?bottom,
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
