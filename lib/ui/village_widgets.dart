import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/farm.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'sprites.dart';
import 'theme.dart';

/// One picture out of a sheet of equally sized ones.
class SheetPicture extends StatelessWidget {
  const SheetPicture(
    this.name, {
    required this.columns,
    this.rows = 1,
    this.column = 0,
    this.row = 0,
    this.tint,
    this.opacity = 1,
    super.key,
  });

  final String name;
  final Color? tint;
  final double opacity;
  final int columns;
  final int rows;
  final int column;
  final int row;

  static double _align(int index, int count) =>
      count == 1 ? 0 : -1 + 2 * index / (count - 1);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final width = box.maxWidth * columns;
      final height = box.maxHeight * rows;
      return ClipRect(
        child: OverflowBox(
          minWidth: width,
          maxWidth: width,
          minHeight: height,
          maxHeight: height,
          alignment: Alignment(_align(column, columns), _align(row, rows)),
          child: Image.asset(
            'assets/images/$name.webp',
            fit: BoxFit.fill,
            color: tint,
            colorBlendMode: tint == null ? null : BlendMode.modulate,
            opacity: AlwaysStoppedAnimation(opacity),
            gaplessPlayback: true,
            excludeFromSemantics: true,
          ),
        ),
      );
    },
  );
}

/// A building with what its level adds: flowers and lanterns in front from the
/// second level on, masts with stars behind it at the third.
class BuildingPicture extends StatelessWidget {
  const BuildingPicture(
    this.building, {
    this.level = 1,
    this.frame = 0,
    super.key,
  });

  final Building building;
  final int level;

  /// The sails of the mill, 0 to 7.
  final int frame;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (level >= 3) _extra('level_back'),
      if (building == Building.mill)
        SheetPicture('mill_frames', columns: 8, column: frame)
      else
        Image.asset(
          'assets/images/${building.name}.webp',
          excludeFromSemantics: true,
        ),
      if (level >= 2) _extra('level_front'),
    ],
  );

  Widget _extra(String name) {
    final picture = Image.asset(
      'assets/images/$name.webp',
      excludeFromSemantics: true,
    );
    // The mill is taller, so its ground is smaller and lower.
    return building == Building.mill
        ? FractionalTranslation(
            translation: const Offset(0, .043),
            child: Transform.scale(scale: .935, child: picture),
          )
        : picture;
  }
}

/// The level of a building as stars, what it gives, and the next level.
class LevelOffer extends StatelessWidget {
  const LevelOffer({
    required this.progress,
    required this.building,
    required this.onUpgrade,
    super.key,
  });

  final Progress progress;
  final Building building;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final level = progress.level(building);
    final last = level == Building.levels;
    final price = last ? 0 : building.upgradePrice(level);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Semantics(
              label: 'Seviye $level',
              child: Row(
                children: [
                  for (var i = 1; i <= Building.levels; i++)
                    Icon(
                      i <= level
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 24,
                      color: Palette.lamp,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${building.perk}: '
                '${building.perks[level - 1]}'
                '${last ? '' : ' → ${building.perks[level]}'}',
                style: const TextStyle(fontSize: 15, height: 1.2),
              ),
            ),
          ],
        ),
        if (!last) ...[
          const SizedBox(height: 6),
          GameButton.text(
            'Yükselt: $price altın',
            sound: null,
            onTap: progress.canUpgrade(building) ? onUpgrade : null,
          ),
          if (progress.gold < price)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${price - progress.gold} altın daha gerek.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
              ),
            ),
        ],
      ],
    );
  }
}

/// A bed of the field with whatever grows in it. The box is as wide as the bed
/// and tall enough for a sunflower.
class BedPicture extends StatelessWidget {
  const BedPicture({
    required this.plant,
    required this.stage,
    required this.width,
    this.open = true,
    super.key,
  });

  final Plant? plant;
  final int stage;

  /// Closed beds are pale and carry a lock.
  final bool open;
  final double width;

  /// The height of the box, and where the soil lies in it.
  static double heightFor(double width) => width * .95;
  static const _soil = .74;

  @override
  Widget build(BuildContext context) {
    final height = heightFor(width);
    final crop = width * .80;
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            width: width,
            height: width / 2,
            top: height * _soil - width / 4,
            child: Image.asset(
              'assets/images/soil.webp',
              excludeFromSemantics: true,
              opacity: AlwaysStoppedAnimation(open ? 1 : .45),
            ),
          ),
          if (!open)
            Positioned(
              left: 0,
              width: width,
              top: height * _soil - 13,
              child: const Icon(
                Icons.lock_rounded,
                size: 26,
                color: Palette.paper,
                shadows: [Shadow(blurRadius: 6)],
              ),
            ),
          if (plant case final plant?)
            Positioned(
              left: (width - crop) / 2,
              width: crop,
              height: crop,
              // The plants stand at 71% of their picture.
              top: height * _soil - crop * .71,
              child: TweenAnimationBuilder<double>(
                key: ValueKey((plant.crop, stage)),
                tween: Tween(begin: still ? 1 : .3, end: 1),
                duration: Duration(milliseconds: still ? 0 : 900),
                curve: Curves.elasticOut,
                builder: (_, t, child) => Transform.scale(
                  scale: t,
                  alignment: const Alignment(0, .42),
                  child: child,
                ),
                child: SheetPicture(
                  'crops',
                  columns: 3,
                  rows: Crop.values.length,
                  column: stage,
                  row: plant.crop.index,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Villagers out on the road, or cheering around a meal.
class VillagersPainter extends CustomPainter {
  VillagersPainter({
    required this.seconds,
    required this.count,
    required this.road,
    required this.feast,
  });

  /// Seconds within the current minute.
  final double seconds;
  final int count;

  /// Height of the road.
  final double road;

  /// Where everyone gathers to eat, if there is a meal.
  final double? feast;

  @override
  void paint(Canvas canvas, Size size) {
    final batch = SpriteBatch(SpriteSheet.soldiers);
    final height = size.height * .21;
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: .22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final people = [
      for (var i = 0; i < count; i++)
        if (feast case final feast?)
          (
            feast + (scatter(i, 51) - .5) * size.width * .26,
            road + (scatter(i, 52) - .2) * size.height * .05,
            Move.cheer,
            i,
          )
        else if (i.isEven)
          (
            // Once around in a minute, so that the loop does not show.
            (scatter(i, 53) + seconds / 60 * (1 + i % 3)) %
                    1 *
                    (size.width + height * 2) -
                height,
            road + scatter(i, 54) * size.height * .035,
            Move.run,
            i,
          )
        else
          (
            size.width * (.05 + scatter(i, 55) * .9),
            road - scatter(i, 56) * size.height * .015,
            Move.idle,
            i,
          ),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    for (final (x, y, move, i) in people) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: height * .28,
          height: height * .08,
        ),
        shadow,
      );
      batch.soldier(
        soldierType(i),
        move,
        // Walkers do not hurry.
        seconds * (move == Move.run ? .6 : 1) + scatter(i, 57) * 2,
        Offset(x, y),
        height,
      );
    }
    batch.draw(canvas);
  }

  @override
  bool shouldRepaint(VillagersPainter old) => true;
}

/// A short burst of drops, soil or sparks.
class Burst {
  const Burst(this.at, this.start, this.color, {this.falls = false});

  final Offset at;

  /// The village clock when it began.
  final double start;
  final Color color;

  /// Drops fall down instead of flying off.
  final bool falls;
}

class BurstPainter extends CustomPainter {
  BurstPainter(this.bursts, this.now);

  final List<Burst> bursts;
  final double now;

  static const life = .9;

  @override
  void paint(Canvas canvas, Size size) {
    final reach = size.height * .16;
    for (final burst in bursts) {
      final t = (now - burst.start) / life;
      if (t < 0 || t >= 1) continue;
      final paint = Paint()
        ..color = burst.color.withValues(alpha: min(1, 2 - 2 * t));
      for (var i = 0; i < 18; i++) {
        final angle = i * 2.4;
        final far = .35 + scatter(i, 61) * .65;
        final offset = burst.falls
            ? Offset(
                cos(angle) * reach * .5 * far,
                reach * (-1.0 + scatter(i, 62) * .5 + t * 1.5),
              )
            : Offset(
                cos(angle) * reach * far * t,
                -reach * far * sin(t * pi) * 1.1 + reach * .4 * t * t,
              );
        canvas.drawCircle(
          burst.at + offset,
          size.height * .010 * (1.2 - t * .7),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(BurstPainter old) => true;
}

/// The time left until a plant is ripe.
class CountdownChip extends StatelessWidget {
  const CountdownChip(this.seconds, {super.key});

  final int seconds;

  static String text(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: Palette.paper,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6)],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.timer_rounded, size: 17, color: Palette.ink),
        const SizedBox(width: 4),
        Text(
          text(seconds),
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
            fontSize: 17,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: Palette.ink,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

/// A dark chip with an icon and a number.
class CountChip extends StatelessWidget {
  const CountChip(this.icon, this.count, this.label, {super.key});

  final IconData icon;
  final int count;

  /// What is counted, for screen readers.
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$count $label',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xD90D242B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x66FFC145), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: Palette.lamp),
          const SizedBox(width: 5),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 17,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: Palette.lamp,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Something in a scene that can be tapped, with a name for screen readers.
class Tappable extends StatelessWidget {
  const Tappable({
    required this.label,
    required this.onTap,
    required this.child,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    enabled: onTap != null,
    excludeSemantics: true,
    onTap: onTap,
    child: MouseRegion(
      cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: child,
      ),
    ),
  );
}

/// A small sign with a name or a price.
class SignTag extends StatelessWidget {
  const SignTag(this.text, {this.icon, this.bright = false, super.key});

  final String text;
  final IconData? icon;
  final bool bright;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
    decoration: BoxDecoration(
      color: bright ? Palette.lamp : const Color(0xE00D242B),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: bright ? Palette.ink : Palette.paper),
          const SizedBox(width: 4),
        ],
        Text(
          text,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: 14,
            height: 1.3,
            fontWeight: FontWeight.w800,
            color: bright ? Palette.ink : Palette.paper,
          ),
        ),
      ],
    ),
  );
}

/// The picture of a product.
class GoodPicture extends StatelessWidget {
  const GoodPicture(this.good, {super.key});

  final Good good;

  @override
  Widget build(BuildContext context) =>
      SheetPicture('goods', columns: Good.values.length, column: good.index);
}

/// What is on the shelf.
class Shelf extends StatelessWidget {
  const Shelf({required this.farm, required this.height, super.key});

  final Farm farm;
  final double height;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xD90D242B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x66FFC145), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final good in Good.values)
            Semantics(
              label: '${good.label}, ${farm.goodsOf(good)} tane',
              excludeSemantics: true,
              child: SizedBox(
                width: height * .85,
                height: height - 8,
                child: Stack(
                  children: [
                    Positioned.fill(
                      right: 8,
                      child: Opacity(
                        opacity: farm.goodsOf(good) == 0 ? .35 : 1,
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: GoodPicture(good),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 2,
                      child: SignTag(
                        '${farm.goodsOf(good)}',
                        bright: farm.goodsOf(good) > 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
