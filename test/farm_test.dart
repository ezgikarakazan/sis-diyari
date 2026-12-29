import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/fraction_castle.dart';
import 'package:sis_diyari/domain/battle.dart';
import 'package:sis_diyari/domain/farm.dart';
import 'package:sis_diyari/domain/progress.dart';
import 'package:sis_diyari/domain/question.dart';

void main() {
  test('a seed is sown, watered twice and picked', () {
    var farm = const Farm(water: 2).openCrate();
    farm = farm.sow(0, Crop.wheat);
    expect(farm.canSow(0, Crop.wheat), isFalse);
    expect(farm.canPick(0), isFalse);
    farm = farm.pour(0).pour(0);
    expect((farm.water, farm.canWater(0), farm.canPick(0)), (0, false, true));
    farm = farm.pick(0);
    expect((farm.food, farm.beds[0]), (Farm.foodPerPlant, null));
    expect(() => farm.pick(0), throwsStateError);
    expect(() => farm.sow(1, Crop.tomato), throwsStateError);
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
      food: 5,
      crates: 2,
    ).openCrate().sow(4, Crop.carrot).pour(4);
    final again = Farm.fromJson(
      jsonDecode(jsonEncode(farm.toJson())) as Map<String, Object?>,
    );
    expect(again.toJson(), farm.toJson());
    expect(again.beds[4]!.stage, 1);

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
    expect(odd.beds[1]!.ripe, isTrue);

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
