import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Small characters drawn in large numbers, with all frames in one image.
enum SpriteSheet {
  soldiers('soldiers', foot: Offset(.449, .915)),
  foggies('foggy_frames', foot: Offset(.5, .94));

  const SpriteSheet(this.file, {required this.foot});

  final String file;

  /// Where the foot is inside a frame.
  final Offset foot;

  static const cell = 240.0;
  static final Map<SpriteSheet, ui.Image> _images = {};

  ui.Image? get image => _images[this];

  Future<void> load() async {
    if (_images.containsKey(this)) return;
    final data = await rootBundle.load('assets/images/$file.webp');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    _images[this] = (await codec.getNextFrame()).image;
  }
}

/// What a soldier is doing, and its frames.
enum Move {
  idle(0, 6, 6),
  run(6, 10, 15),
  strike(16, 8, 11),
  cheer(24, 8, 9);

  const Move(this.first, this.count, this.speed);

  final int first;
  final int count;

  /// Frames per second.
  final double speed;
}

/// Draws many frames of the same image in a single call.
class SpriteBatch {
  SpriteBatch(this.sheet);

  final SpriteSheet sheet;
  final _transforms = <RSTransform>[];
  final _rects = <Rect>[];
  final _colors = <Color>[];

  static const soldierTypes = 4;

  void soldier(
    int type,
    Move move,
    double time,
    Offset foot,
    double size, {
    Color tint = Colors.white,
    double turn = 0,
  }) {
    final frame = move.first + (time * move.speed).floor() % move.count;
    _add(frame % 8, type * 4 + frame ~/ 8, foot, size, tint, turn);
  }

  void foggy(
    double time,
    Offset foot,
    double size, {
    Color tint = Colors.white,
    double turn = 0,
  }) => _add((time * 12).floor() % 8, 0, foot, size, tint, turn);

  /// A fog creature dissolving into light. [t] is 0–1.
  void puff(double t, Offset foot, double size) =>
      _add((t * 8).floor().clamp(0, 7), 1, foot, size, Colors.white, 0);

  void _add(int col, int row, Offset at, double size, Color tint, double turn) {
    const c = SpriteSheet.cell;
    _transforms.add(
      RSTransform.fromComponents(
        rotation: turn,
        scale: size / c,
        anchorX: sheet.foot.dx * c,
        anchorY: sheet.foot.dy * c,
        translateX: at.dx,
        translateY: at.dy,
      ),
    );
    _rects.add(Rect.fromLTWH(col * c + 1, row * c + 1, c - 2, c - 2));
    _colors.add(tint);
  }

  void draw(Canvas canvas) {
    final image = sheet.image;
    if (image != null && _rects.isNotEmpty) {
      canvas.drawAtlas(
        image,
        _transforms,
        _rects,
        _colors,
        BlendMode.modulate,
        null,
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    _transforms.clear();
    _rects.clear();
    _colors.clear();
  }
}

/// A fixed random number for each soldier, 0–1.
double scatter(int index, int salt) {
  final x = sin(index * 127.1 + salt * 311.7) * 43758.5453;
  return x - x.floorToDouble();
}

/// Neighbours should not all be the same type.
int soldierType(int index) =>
    (scatter(index, 17) * SpriteBatch.soldierTypes).floor();

Color nightTint(double light) =>
    Color.lerp(const Color(0xFFB4C6D4), Colors.white, min(1, light * 1.6))!;
