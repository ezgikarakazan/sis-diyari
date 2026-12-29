import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/content/village_unlocks.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/farm.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';

void main() {
  test('bread and better buildings', () {
    var progress = const Progress(
      grade: 5,
      gold: 2000,
      farm: Farm(goods: {Good.wheat: 5}),
    ).build(Building.bakery);
    progress = progress.bake(right: true);
    expect(progress.farm.goodsOf(Good.bread), 3);
    expect(progress.farm.goodsOf(Good.wheat), 3);
    expect(progress.farm.water, 1);
    for (final building in Building.values) {
      expect(building.perks, hasLength(Building.levels));
      if (progress.canBuild(building)) progress = progress.build(building);
      final before = progress.gold;
      progress = progress.copyWith(gold: 1000).upgrade(building);
      expect(progress.gold, 1000 - building.price);
      progress = progress.upgrade(building);
      expect(progress.level(building), Building.levels);
      expect(progress.canUpgrade(building), isFalse);
      progress = progress.copyWith(gold: before);
    }
    final again = Progress.fromJson(
      jsonDecode(jsonEncode(progress.toJson())) as Map<String, Object?>,
    );
    expect(again.level(Building.mill), 3);
    progress = again.bake(right: false);
    expect(progress.farm.goodsOf(Good.bread), 3 + 4);
    expect(progress.canBake, isFalse);
    expect(progress.restarted().level(Building.mill), 0);
  });

  test('a seed is sown, watered twice and picked', () {
    var farm = const Farm(water: 2).openCrate();
    farm = farm.sow(0, Crop.wheat, 1000);
    expect(farm.canSow(0, Crop.wheat), isFalse);
    expect(farm.canPick(0, 1000), isFalse);
    farm = farm.pour(0, 1000).pour(0, 1000);
    expect(farm.water, 0);
    expect(farm.canPick(0, 1000), isTrue);
    farm = farm.pick(0, 1000);
    expect((farm.food, farm.beds[0]), (Farm.foodPerPlant, null));
    expect(() => farm.pick(0, 1000), throwsStateError);
    expect(() => farm.sow(1, Crop.tomato, 1000), throwsStateError);
  });

  test('a plant is ripe after five minutes, or sooner with water', () {
    const plant = Plant(Crop.wheat, 1300);
    expect(plant.secondsLeft(1000), Plant.growSeconds);
    expect([1000, 1149, 1150, 1299, 1300, 9999].map(plant.stage), [
      0,
      0,
      1,
      1,
      2,
      2,
    ]);
    final once = plant.watered(1060);
    expect(once.secondsLeft(1060), 240 - Plant.waterSeconds);
    expect(once.watered(1060).isRipe(1060), isTrue);
    // A clock that was turned back never makes anyone wait longer.
    expect(plant.secondsLeft(5), Plant.growSeconds);
  });

  test('the land map opens the village step by step', () {
    Progress after(int castle, int regions, {int grade = 6}) => Progress(
      grade: grade,
      castles: {
        castlesOf(6)[castle].id: CastleProgress(securedRegions: regions),
      },
    );
    const fresh = Progress(grade: 6);
    expect(isOpen(fresh, Building.library), isTrue);
    expect(
      [for (var i = 0; i < 6; i++) isBedOpen(fresh, i)],
      [true, true, false, false, false, false],
    );
    expect(isOpen(after(0, 1), Building.barracks), isFalse);
    expect(isBedOpen(after(0, 1), 2), isTrue);
    expect(isOpen(after(0, 2), Building.barracks), isTrue);
    expect(isOpen(after(1, 2), Building.canteen), isTrue);
    expect(isOpen(after(2, 2), Building.mill), isTrue);
    // Nothing closes when the school year changes.
    expect(isOpen(after(2, 2, grade: 8), Building.mill), isTrue);
    for (final grade in Progress.grades) {
      for (final castle in castlesOf(grade)) {
        expect(giftsOf(castle), isNotEmpty);
      }
    }
  });

  test('every kind of seed comes round', () {
    var farm = const Farm(crates: 2);
    farm = farm.openCrate().openCrate();
    expect(farm.seeds.keys, containsAll(Crop.values));
    expect(farm.openCrate, throwsStateError);
  });

  test('the farm survives saving, and odd values do no harm', () {
    final farm = const Farm(
      water: 3,
      goods: {Good.egg: 5},
      crates: 2,
    ).openCrate().sow(4, Crop.carrot, 1000).pour(4, 1000);
    final again = Farm.fromJson(
      jsonDecode(jsonEncode(farm.toJson())) as Map<String, Object?>,
    );
    expect(again.toJson(), farm.toJson());
    expect(again.beds[4]!.stage(1000), 1);

    final odd = Farm.fromJson({
      'seeds': {'wheat': -3, 'stone': 9},
      'beds': [
        1,
        {'crop': 'tomato', 'stage': 99},
      ],
      'water': 'much',
    });
    expect(odd.seeds, isEmpty);
    expect(odd.water, 0);
    expect(odd.beds, hasLength(Farm.bedCount));
    expect(odd.beds[1]!.isRipe(1000), isTrue);

    // Games saved before there was a field get their first crate.
    expect(Progress.fromJson(const {'gold': 5}).farm.crates, 1);
  });

  test('right answers bring water, freed regions bring seeds', () {
    var progress = const Progress(grade: 5, farm: Farm(crates: 0));
    final battle = Battle(
      castle: fractionCastle,
      gold: 0,
      siege: const Siege(hits: 11),
      random: Random(2),
    );
    for (var i = 1; i <= 2; i++) {
      battle.choose(Difficulty.easy);
      progress = progress.afterAnswer(
        battle,
        battle.answer(battle.question!.answer),
        0,
      );
      expect(progress.farm.water, i);
      expect(progress.farm.crates, i == 2 ? 1 : 0);
    }
  });

  test('jobs never touch a siege', () {
    var progress = Progress(
      grade: 5,
      castles: {
        fractionCastle.id: const CastleProgress(
          siege: Siege(regions: 2, hits: 14),
        ),
      },
    );
    final job = progress.startJob(fractionCastle)..choose(Difficulty.hard);
    progress = progress.afterAnswer(
      job,
      job.answer(job.question!.answer),
      0,
      practice: true,
    );
    final siege = progress.castle(fractionCastle.id).siege;
    expect((siege.regions, siege.hits), (2, 14));
    expect(progress.gold, Difficulty.hard.gold);
    expect(progress.finishJob().farm.crates, progress.farm.crates + 1);
  });
}
