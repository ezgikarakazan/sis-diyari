/// What can grow in the village field. The order is that of the pictures.
enum Crop {
  wheat('Buğday'),
  carrot('Havuç'),
  tomato('Domates'),
  sunflower('Ayçiçeği');

  const Crop(this.label);

  final String label;
}

/// A bed with something growing in it.
class Plant {
  const Plant(this.crop, [this.stage = 0]);

  static Plant? fromJson(Object? json) {
    if (json case {'crop': final String name, 'stage': final int stage}) {
      for (final crop in Crop.values) {
        if (crop.name == name) return Plant(crop, stage.clamp(0, ripeStage));
      }
    }
    return null;
  }

  static const ripeStage = 2;

  final Crop crop;

  /// 0 is a sprout, [ripeStage] is ready to pick. One watering, one stage.
  final int stage;

  bool get ripe => stage >= ripeStage;

  Map<String, Object?> toJson() => {'crop': crop.name, 'stage': stage};
}

/// The village field. Plants wait for the player: nothing withers, and nothing
/// depends on the clock.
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

  Farm sow(int bed, Crop crop) {
    _expect(canSow(bed, crop));
    return _with(
      seeds: {...seeds, crop: seedsOf(crop) - 1},
      beds: _changed(bed, Plant(crop)),
    );
  }

  bool canWater(int bed) => water > 0 && beds[bed] != null && !beds[bed]!.ripe;

  Farm pour(int bed) {
    _expect(canWater(bed));
    final plant = beds[bed]!;
    return _with(
      water: water - 1,
      beds: _changed(bed, Plant(plant.crop, plant.stage + 1)),
    );
  }

  bool canPick(int bed) => beds[bed]?.ripe ?? false;

  Farm pick(int bed) {
    _expect(canPick(bed));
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
