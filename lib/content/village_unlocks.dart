import '../domain/farm.dart';
import '../domain/progress.dart';
import '../domain/question.dart';
import 'castles.dart';

/// Something in the village that opens once enough regions around a castle are
/// free. This ties the village to the land map.
class Unlock {
  const Unlock(this.castle, this.regions);

  /// Index among the four castles of a school year.
  final int castle;
  final int regions;

  /// Work done in another school year counts too, so nothing closes again.
  bool isOpen(Progress progress) => Progress.grades.any(
    (grade) => _freed(progress, castlesOf(grade)[castle]) >= regions,
  );

  /// The castle to march to in the player's school year.
  Castle castleFor(Progress progress) => castlesOf(progress.grade!)[castle];

  int freed(Progress progress) => _freed(progress, castleFor(progress));

  static int _freed(Progress progress, Castle castle) =>
      progress.castle(castle.id).securedRegions;
}

/// Null for what is open from the start.
Unlock? unlockOf(Building building) => switch (building) {
  Building.library => null,
  Building.barracks => const Unlock(0, 2),
  Building.canteen => const Unlock(1, 2),
  Building.mill => const Unlock(2, 2),
  Building.market => const Unlock(3, 2),
  Building.bakery => const Unlock(1, 5),
  Building.school => const Unlock(0, 5),
  Building.lab => const Unlock(2, 5),
};

/// The first two beds are open, each castle opens one more.
Unlock? unlockOfBed(int bed) => bed < 2 ? null : Unlock(bed - 2, 1);

bool isOpen(Progress progress, Building building) =>
    progress.buildings.contains(building) ||
    (unlockOf(building)?.isOpen(progress) ?? true);

bool isBedOpen(Progress progress, int bed) =>
    progress.farm.beds[bed] != null ||
    (unlockOfBed(bed)?.isOpen(progress) ?? true);

/// What a castle brings to the village, by the number of regions it takes.
List<(int, String)> giftsOf(Castle castle) {
  final index = castlesOf(castle.grade).indexOf(castle);
  return [
    for (var bed = 0; bed < Farm.bedCount; bed++)
      if (unlockOfBed(bed) case Unlock(castle: final i, :final regions)
          when i == index)
        (regions, 'yeni bir tarla'),
    for (final building in Building.values)
      if (unlockOf(building) case Unlock(castle: final i, :final regions)
          when i == index)
        (regions, building.label),
  ];
}
