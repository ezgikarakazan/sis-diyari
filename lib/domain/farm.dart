import 'dart:math';

/// What can grow in the village field. The order is that of the pictures.
enum Crop {
  wheat('Buğday'),
  carrot('Havuç'),
  tomato('Domates'),
  sunflower('Ayçiçeği');

  const Crop(this.label);

  final String label;
}

/// A bed with something growing in it. Times are seconds since 1970, so plants
/// keep growing while the game is closed.
class Plant {
  const Plant(this.crop, this.readyAt);

  static Plant? fromJson(Object? json) {
    if (json case {'crop': final String name}) {
      for (final crop in Crop.values) {
        if (crop.name == name) {
          // Plants saved before there was a clock are simply ready.
          return Plant(crop, json['ready'] is int ? json['ready']! as int : 0);
        }
      }
    }
    return null;
  }

  /// Five minutes from seed to harvest.
  static const growSeconds = 5 * 60;

  /// How much sooner a drop of water makes it ready. Two drops are enough.
  static const waterSeconds = growSeconds ~/ 2;

  final Crop crop;
  final int readyAt;

  /// Seconds left at [now]. Never more than the full time, even when the
  /// device's clock was changed.
  int secondsLeft(int now) => (readyAt - now).clamp(0, growSeconds);

  bool isRipe(int now) => secondsLeft(now) == 0;

  /// The picture to show: a sprout, a young plant, or a ripe one.
  int stage(int now) => isRipe(now)
      ? 2
      : secondsLeft(now) <= growSeconds ~/ 2
      ? 1
      : 0;

  Plant watered(int now) =>
      Plant(crop, now + max(0, secondsLeft(now) - waterSeconds));

  Map<String, Object?> toJson() => {'crop': crop.name, 'ready': readyAt};
}

/// The village field. Plants ripen on their own and then wait for the player:
/// nothing ever withers.
class Farm {
  const Farm({
    this.seeds = const {},
    this.beds = const [null, null, null, null, null, null],
    this.water = 0,
    this.food = 0,
    this.crates = 1,
    this.opened = 0,
  });

  /// Missing or odd values fall back to those of a new game.
  factory Farm.fromJson(Object? json) {
    if (json is! Map<String, Object?>) return const Farm();
    int count(Object? value) => value is int && value > 0 ? value : 0;
    final seeds = json['seeds'];
    final beds = json['beds'];
    return Farm(
      seeds: {
        if (seeds is Map)
          for (final crop in Crop.values)
            if (count(seeds[crop.name]) > 0) crop: count(seeds[crop.name]),
      },
      beds: [
        for (var i = 0; i < bedCount; i++)
          beds is List && i < beds.length ? Plant.fromJson(beds[i]) : null,
      ],
      water: count(json['water']),
      food: count(json['food']),
      crates: count(json['crates']),
      opened: count(json['opened']),
    );
  }

  static const bedCount = 6;
  static const foodPerPlant = 2;

  final Map<Crop, int> seeds;
  final List<Plant?> beds;

  /// One drop for every correct answer.
  final int water;
  final int food;

  /// Seed crates the plane has not brought yet.
  final int crates;

  /// How many crates have been opened, which decides what is in the next one.
  final int opened;

  int seedsOf(Crop crop) => seeds[crop] ?? 0;

  /// What the next crate holds. Every kind comes round in turn.
  List<Crop> get nextCrate {
    final kinds = Crop.values.length;
    return [
      Crop.values[opened * 2 % kinds],
      Crop.values[opened * 2 % kinds],
      Crop.values[(opened * 2 + 1) % kinds],
    ];
  }

  Farm openCrate() {
    _expect(crates > 0);
    final next = {...seeds};
    for (final crop in nextCrate) {
      next[crop] = (next[crop] ?? 0) + 1;
    }
    return _with(seeds: next, crates: crates - 1, opened: opened + 1);
  }

  bool canSow(int bed, Crop crop) => beds[bed] == null && seedsOf(crop) > 0;

  Farm sow(int bed, Crop crop, int now) {
    _expect(canSow(bed, crop));
    return _with(
      seeds: {...seeds, crop: seedsOf(crop) - 1},
      beds: _changed(bed, Plant(crop, now + Plant.growSeconds)),
    );
  }

  bool canWater(int bed, int now) =>
      water > 0 && beds[bed] != null && !beds[bed]!.isRipe(now);

  Farm pour(int bed, int now) {
    _expect(canWater(bed, now));
    return _with(
      water: water - 1,
      beds: _changed(bed, beds[bed]!.watered(now)),
    );
  }

  bool canPick(int bed, int now) => beds[bed]?.isRipe(now) ?? false;

  Farm pick(int bed, int now) {
    _expect(canPick(bed, now));
    return _with(food: food + foodPerPlant, beds: _changed(bed, null));
  }

  Farm addWater() => _with(water: water + 1);
  Farm addCrate() => _with(crates: crates + 1);
  Farm eat(int amount) {
    _expect(food >= amount);
    return _with(food: food - amount);
  }

  List<Plant?> _changed(int bed, Plant? plant) => [
    for (final (i, old) in beds.indexed) i == bed ? plant : old,
  ];

  Farm _with({
    Map<Crop, int>? seeds,
    List<Plant?>? beds,
    int? water,
    int? food,
    int? crates,
    int? opened,
  }) => Farm(
    seeds: seeds ?? this.seeds,
    beds: beds ?? this.beds,
    water: water ?? this.water,
    food: food ?? this.food,
    crates: crates ?? this.crates,
    opened: opened ?? this.opened,
  );

  void _expect(bool condition) {
    if (!condition) throw StateError('This is not possible on the farm now');
  }

  Map<String, Object?> toJson() => {
    'seeds': {
      for (final MapEntry(:key, :value) in seeds.entries)
        if (value > 0) key.name: value,
    },
    'beds': [for (final plant in beds) plant?.toJson()],
    'water': water,
    'food': food,
    'crates': crates,
    'opened': opened,
  };
}
