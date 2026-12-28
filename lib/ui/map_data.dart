import 'package:flutter/widgets.dart';

/// Where everything is on a rendered map, as fractions of the picture.
class MapData {
  const MapData(
    this.name, {
    required this.aspect,
    required this.centers,
    required this.roads,
    required this.fogRects,
    required this.borders,
  });

  final String name;
  final double aspect;

  /// Region centres. 0 is the camp; on a castle map the last one is the gate.
  final List<Offset> centers;

  /// The road from each region to the next.
  final List<List<Offset>> roads;

  /// Where the fog layers go, starting with region 1.
  final List<Rect> fogRects;
  final List<List<Offset>> borders;

  String picture(String layer) => 'maps/$name/$layer';

  /// Loads the pictures, so the map does not appear in pieces.
  Future<void> precache(BuildContext context) => Future.wait([
    for (final layer in [
      'map',
      'sea_night',
      for (var i = 1; i <= fogRects.length; i++) 'fog_$i',
    ])
      precacheImage(
        AssetImage('assets/images/${picture(layer)}.webp'),
        context,
      ),
  ]);
}
