import 'dart:math';

import 'battle.dart';
import 'question.dart';

/// What the player has achieved in one castle.
class CastleProgress {
  const CastleProgress({this.securedRegions = 0, this.bestStars = 0});

  factory CastleProgress.fromJson(Map<String, Object?> json) => CastleProgress(
    securedRegions: _count(json['securedRegions']),
    bestStars: min(BattleRules.startingShields, _count(json['bestStars'])),
  );

  final int securedRegions;
  final int bestStars;

  bool get freed => bestStars > 0;

  Map<String, Object?> toJson() => {
    'securedRegions': securedRegions,
    'bestStars': bestStars,
  };
}

/// A topic that was missed: a foggy page. It returns the next day and again
/// two days later. Correct answers on two different days clear it.
class FoggyPage {
  const FoggyPage({
    required this.castleId,
    required this.topic,
    required this.due,
    required this.lostGold,
    this.lastRight,
  });

  static FoggyPage? fromJson(Object? json) {
    if (json case {
      'castle': final String castleId,
      'topic': final String topic,
      'due': final int due,
    }) {
      return FoggyPage(
        castleId: castleId,
        topic: topic,
        due: due,
        lostGold: _count(json['lostGold']),
        lastRight: json['lastRight'] is int ? json['lastRight']! as int : null,
      );
    }
    return null;
  }

  final String castleId;
  final String topic;

  /// The day it may be asked again.
  final int due;

  /// Given back once the topic is learned.
  final int lostGold;

  /// The day of the first correct answer, if there has been one.
  final int? lastRight;

  Map<String, Object?> toJson() => {
    'castle': castleId,
    'topic': topic,
    'due': due,
    'lostGold': lostGold,
    'lastRight': ?lastRight,
  };
}

/// What can be built in the town.
enum Building {
  library(
    'Kütüphane',
    100,
    'Bilemediğin konular burada sisli sayfa olur. Aydınlattıkça ek altın '
        'kazanırsın.',
  ),
  barracks(
    'Kışla',
    150,
    'Okçu ve Kalkancı savaşta sana yardım eder. Her biri savaş başına bir kez '
        'kullanılır.',
  );

  const Building(this.label, this.price, this.purpose);

  final String label;
  final int price;
  final String purpose;
}

/// Everything that is kept when the game closes. Holds no personal data.
class Progress {
  const Progress({
    this.gold = 0,
    this.army = BattleRules.startingArmy,
    this.castles = const {},
    this.pages = const [],
    this.buildings = const {},
    this.recent = const [],
    this.storySeen = false,
    this.endingSeen = false,
    this.muted = false,
  });

  /// Missing or odd values fall back to those of a new game.
  factory Progress.fromJson(Map<String, Object?> json) {
    final castles = json['castles'];
    final pages = json['pages'];
    final buildings = json['buildings'];
    final recent = json['recent'];
    return Progress(
      gold: _count(json['gold']),
      army: max(BattleRules.startingArmy, _count(json['army'])),
      castles: {
        if (castles is Map<String, Object?>)
          for (final MapEntry(:key, :value) in castles.entries)
            if (value is Map<String, Object?>)
              key: CastleProgress.fromJson(value),
      },
      pages: [
        if (pages is List)
          for (final page in pages) ?FoggyPage.fromJson(page),
      ],
      buildings: {
        if (buildings is List)
          for (final building in Building.values)
            if (buildings.contains(building.name)) building,
      },
      recent: [if (recent is List) ...recent.whereType<bool>()],
      storySeen: json['storySeen'] == true,
      endingSeen: json['endingSeen'] == true,
      muted: json['muted'] == true,
    );
  }

  final int gold;
  final int army;

  /// By castle id.
  final Map<String, CastleProgress> castles;

  /// Missed topics that are not learned yet.
  final List<FoggyPage> pages;
  final Set<Building> buildings;

  /// The latest first tries, for the quiet difficulty adjustment.
  final List<bool> recent;
  final bool storySeen;
  final bool endingSeen;
  final bool muted;

  CastleProgress castle(String id) => castles[id] ?? const CastleProgress();

  /// Units open once the barracks stand.
  Set<Unit> get units =>
      buildings.contains(Building.barracks) ? Unit.values.toSet() : const {};

  /// Topics of a castle that should come up again on [today].
  List<String> dueTopics(String castleId, int today) => [
    for (final page in pages)
      if (page.castleId == castleId && page.due <= today) page.topic,
  ];

  bool canBuild(Building building) =>
      !buildings.contains(building) && gold >= building.price;

  Progress build(Building building) {
    if (!canBuild(building)) throw StateError('Cannot build $building');
    return copyWith(
      gold: gold - building.price,
      buildings: {...buildings, building},
    );
  }

  /// A battle that continues from here.
  Battle startBattle(Castle castle, int today) => Battle(
    castle: castle,
    gold: gold,
    army: army,
    securedRegions: this.castle(castle.id).securedRegions,
    units: units,
    dueTopics: dueTopics(castle.id, today),
    recent: recent,
  );

  /// A single question on a foggy page, outside any battle.
  Battle startPractice(Castle castle, FoggyPage page) => Battle(
    castle: castle,
    gold: gold,
    army: army,
    securedRegions: BattleRules.pathLength + 1,
    dueTopics: [page.topic],
    recent: recent,
  );

  Progress copyWith({
    int? gold,
    int? army,
    Map<String, CastleProgress>? castles,
    List<FoggyPage>? pages,
    Set<Building>? buildings,
    List<bool>? recent,
    bool? storySeen,
    bool? endingSeen,
    bool? muted,
  }) => Progress(
    gold: gold ?? this.gold,
    army: army ?? this.army,
    castles: castles ?? this.castles,
    pages: pages ?? this.pages,
    buildings: buildings ?? this.buildings,
    recent: recent ?? this.recent,
    storySeen: storySeen ?? this.storySeen,
    endingSeen: endingSeen ?? this.endingSeen,
    muted: muted ?? this.muted,
  );

  /// Takes over a battle after an answer. Call it once per answer, because it
  /// also keeps the record of missed topics.
  Progress afterAnswer(
    Battle battle,
    AnswerResult result,
    int today, {
    bool practice = false,
  }) {
    final pages = [...this.pages];
    final topic = battle.topic;
    final id = battle.castle.id;
    final index = pages.indexWhere((p) => p.castleId == id && p.topic == topic);
    final page = index == -1 ? null : pages[index];

    if (topic != null && result == AnswerResult.failed) {
      final missed = FoggyPage(
        castleId: id,
        topic: topic,
        due: today + 1,
        lostGold: (page?.lostGold ?? 0) + 2 * BattleRules.wrongAnswerGold,
        lastRight: page?.lastRight,
      );
      page == null ? pages.add(missed) : pages[index] = missed;
    } else if (page != null &&
        result == AnswerResult.correct &&
        page.due <= today) {
      final bonus = practice ? BattleRules.libraryGold : 0;
      if (page.lastRight != null && page.lastRight != today) {
        pages.removeAt(index);
        battle.reward(page.topic, page.lostGold + bonus);
      } else {
        pages[index] = FoggyPage(
          castleId: id,
          topic: page.topic,
          due: today + 2,
          lostGold: page.lostGold,
          lastRight: today,
        );
      }
    }

    final next = copyWith(
      gold: battle.gold,
      pages: pages,
      recent: battle.recent,
    );
    if (practice) return next;
    return next.copyWith(
      army: battle.army,
      castles: {
        ...castles,
        id: CastleProgress(
          securedRegions: battle.securedRegions,
          bestStars: max(castle(id).bestStars, battle.stars),
        ),
      },
    );
  }

  /// A new game. Settings stay as they are.
  Progress restarted() => Progress(muted: muted);

  Map<String, Object?> toJson() => {
    'version': 1,
    'gold': gold,
    'army': army,
    'castles': {
      for (final MapEntry(:key, :value) in castles.entries) key: value.toJson(),
    },
    'pages': [for (final page in pages) page.toJson()],
    'buildings': [for (final building in buildings) building.name],
    'recent': recent,
    'storySeen': storySeen,
    'endingSeen': endingSeen,
    'muted': muted,
  };
}

/// Days since 1970 on the device's own calendar.
int dayNumber(DateTime time) =>
    DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

int _count(Object? value) => value is int && value > 0 ? value : 0;
