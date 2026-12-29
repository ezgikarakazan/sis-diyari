import 'dart:math';

/// What the village produces. The order is that of the pictures.
enum Good {
  wheat('Buğday', 3),
  carrot('Havuç', 3),
  tomato('Domates', 4),
  sunflower('Ayçiçeği', 4),
  egg('Yumurta', 5),
  wool('Yün', 8, edible: false),
  honey('Bal', 7),
  bread('Ekmek', 9);

  const Good(this.label, this.price, {this.edible = true});

  final String label;

  /// Gold for one at the market.
  final int price;
  final bool edible;
}

/// Animals that can be bought. Fed once, all animals of a pen give one
/// product each.
enum Animal {
  chicken('Tavuk', 40, Good.wheat, Good.egg),
  sheep('Koyun', 80, Good.carrot, Good.wool),
  bees('Arı kovanı', 60, Good.sunflower, Good.honey);

  const Animal(this.label, this.price, this.feed, this.product);

  final String label;
  final int price;
  final Good feed;
  final Good product;
}

/// Animals of one kind.
class Pen {
  const Pen({this.count = 0, this.readyAt});

  factory Pen.fromJson(Object? json) => json is Map && json['count'] is int
      ? Pen(
          count: (json['count'] as int).clamp(0, limit),
          readyAt: json['ready'] is int ? json['ready'] as int : null,
        )
      : const Pen();

  static const limit = 3;

  final int count;

  /// When the products are ready. Null while the animals are hungry.
  final int? readyAt;

  bool get hungry => count > 0 && readyAt == null;
  int secondsLeft(int now) =>
      readyAt == null ? 0 : (readyAt! - now).clamp(0, Plant.growSeconds);
  bool isReady(int now) => readyAt != null && secondsLeft(now) == 0;
  bool isBusy(int now) => secondsLeft(now) > 0;

  Map<String, Object?> toJson() => {'count': count, 'ready': ?readyAt};
}

/// What can grow in the village field. The order is that of the pictures.
enum Crop {
  wheat('Buğday'),
  carrot('Havuç'),
  tomato('Domates'),
  sunflower('Ayçiçeği');

  const Crop(this.label);

  final String label;

  Good get good => Good.values.byName(name);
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
    this.goods = const {},
    this.pens = const {},
    this.crates = 1,
    this.opened = 0,
  });

  /// Missing or odd values fall back to those of a new game.
  factory Farm.fromJson(Object? json) {
    if (json is! Map<String, Object?>) return const Farm();
    int count(Object? value) => value is int && value > 0 ? value : 0;
    final seeds = json['seeds'];
    final beds = json['beds'];
    final goods = json['goods'];
    final pens = json['pens'];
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
      goods: {
        if (goods is Map) ...{
          for (final good in Good.values)
            if (count(goods[good.name]) > 0) good: count(goods[good.name]),
        } else if (count(json['food']) > 0)
          // Food was a single number before there were different goods.
          Good.wheat: count(json['food']),
      },
      pens: {
        if (pens is Map)
          for (final animal in Animal.values)
            if (pens[animal.name] != null)
              animal: Pen.fromJson(pens[animal.name]),
      },
      crates: count(json['crates']),
      opened: count(json['opened']),
    );
  }

  static const bedCount = 6;
  static const foodPerPlant = 2;
  static const wheatPerBatch = 2;

  final Map<Crop, int> seeds;
  final List<Plant?> beds;

  /// One drop for every correct answer.
  final int water;
  final Map<Good, int> goods;
  final Map<Animal, Pen> pens;

  /// Seed crates the plane has not brought yet.
  final int crates;

  /// How many crates have been opened, which decides what is in the next one.
  final int opened;

  int seedsOf(Crop crop) => seeds[crop] ?? 0;
  int goodsOf(Good good) => goods[good] ?? 0;
  Pen pen(Animal animal) => pens[animal] ?? const Pen();

  /// Everything that can go on a table.
  int get food => [
    for (final good in Good.values)
      if (good.edible) goodsOf(good),
  ].fold(0, (sum, n) => sum + n);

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
    return _with(
      goods: _plus(beds[bed]!.crop.good, foodPerPlant),
      beds: _changed(bed, null),
    );
  }

  Farm addWater() => _with(water: water + 1);
  Farm addCrate() => _with(crates: crates + 1);
  Farm eat(int amount) {
    _expect(food >= amount);
    final next = {...goods};
    for (var i = 0; i < amount; i++) {
      // Always from what there is most of.
      final most = Good.values
          .where((good) => good.edible)
          .reduce((a, b) => (next[b] ?? 0) > (next[a] ?? 0) ? b : a);
      next[most] = next[most]! - 1;
    }
    return _with(goods: next);
  }

  bool get canBake => goodsOf(Good.wheat) >= wheatPerBatch;

  Farm bake(int loaves) {
    _expect(canBake);
    return _with(goods: _plus(Good.wheat, -wheatPerBatch))._withBread(loaves);
  }

  Farm _withBread(int loaves) => _with(goods: _plus(Good.bread, loaves));

  /// Takes goods off the shelf. The market calls this.
  Farm sell(Map<Good, int> sold) {
    final next = {...goods};
    for (final MapEntry(key: good, value: n) in sold.entries) {
      _expect(goodsOf(good) >= n);
      next[good] = goodsOf(good) - n;
    }
    return _with(goods: next);
  }

  Farm addAnimal(Animal animal) {
    final old = pen(animal);
    _expect(old.count < Pen.limit);
    return _withPen(animal, Pen(count: old.count + 1, readyAt: old.readyAt));
  }

  bool canFeed(Animal animal) => pen(animal).hungry && goodsOf(animal.feed) > 0;

  Farm feed(Animal animal, int now) {
    _expect(canFeed(animal));
    return _with(goods: _plus(animal.feed, -1))._withPen(
      animal,
      Pen(count: pen(animal).count, readyAt: now + Plant.growSeconds),
    );
  }

  /// Water helps animals as it helps plants.
  bool canRefresh(Animal animal, int now) =>
      water > 0 && pen(animal).isBusy(now);

  Farm refresh(Animal animal, int now) {
    _expect(canRefresh(animal, now));
    final old = pen(animal);
    final left = max(0, old.secondsLeft(now) - Plant.waterSeconds);
    return _with(water: water - 1)
        ._withPen(animal, Pen(count: old.count, readyAt: now + left));
  }

  Farm collect(Animal animal, int now) {
    final old = pen(animal);
    _expect(old.isReady(now));
    return _with(goods: _plus(animal.product, old.count))
        ._withPen(animal, Pen(count: old.count));
  }

  Map<Good, int> _plus(Good good, int n) => {...goods, good: goodsOf(good) + n};

  Farm _withPen(Animal animal, Pen pen) => _with(pens: {...pens, animal: pen});

  List<Plant?> _changed(int bed, Plant? plant) => [
    for (final (i, old) in beds.indexed) i == bed ? plant : old,
  ];

  Farm _with({
    Map<Crop, int>? seeds,
    List<Plant?>? beds,
    int? water,
    Map<Good, int>? goods,
    Map<Animal, Pen>? pens,
    int? crates,
    int? opened,
  }) => Farm(
    seeds: seeds ?? this.seeds,
    beds: beds ?? this.beds,
    water: water ?? this.water,
    goods: goods ?? this.goods,
    pens: pens ?? this.pens,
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
    'goods': {
      for (final MapEntry(:key, :value) in goods.entries)
        if (value > 0) key.name: value,
    },
    'pens': {
      for (final MapEntry(:key, :value) in pens.entries)
        key.name: value.toJson(),
    },
    'crates': crates,
    'opened': opened,
  };
}
