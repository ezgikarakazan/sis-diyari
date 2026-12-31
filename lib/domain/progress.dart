import 'dart:math';

import 'battle.dart';
import 'companion.dart';
import 'farm.dart';
import 'medal.dart';
import 'rank.dart';
import 'ware.dart';
import 'question.dart';
import 'week_quest.dart';

/// What the player has achieved in one castle.
class CastleProgress {
  const CastleProgress({
    this.securedRegions = 0,
    this.bestStars = 0,
    this.siege = const Siege(),
  });

  factory CastleProgress.fromJson(Map<String, Object?> json) => CastleProgress(
    securedRegions: _count(json['securedRegions']),
    bestStars: min(3, _count(json['bestStars'])),
    siege: Siege(
      regions: min(BattleRules.pathLength, _count(json['regions'])),
      hits: _count(json['hits']),
      shields: _count(json['shields']) == 0
          ? BattleRules.startingShields
          : _count(json['shields']),
      missed: _count(json['missed']),
    ),
  );

  final int securedRegions;
  final int bestStars;

  /// The siege under way.
  final Siege siege;

  bool get freed => bestStars > 0;

  Map<String, Object?> toJson() => {
    'securedRegions': securedRegions,
    'bestStars': bestStars,
    if (siege.started) ...{
      'regions': siege.regions,
      'hits': siege.hits,
      'shields': siege.shields,
      'missed': siege.missed,
    },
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

/// What can be built in the village.
enum Building {
  library(
    'Kütüphane',
    100,
    'Bilemediğin konular burada sisli sayfa olur. Aydınlattıkça ek altın '
        'kazanırsın.',
    perks: [BattleRules.libraryGold, 15, 20],
    perk: 'Aydınlanan sayfa başına ek altın',
  ),
  barracks(
    'Kışla',
    150,
    'Okçu ve Kalkancı savaşta sana yardım eder. Kışla büyüdükçe Atlı, Şifacı '
        've Mühendis de gelir.',
    perks: [0, 2, 4],
    perk: 'Kurtarılan bölge başına ek asker',
  ),
  canteen(
    'Yemekhane',
    120,
    'Tarladan topladıklarınla halka sofra kurarsın. Karnı doyan köylüler '
        'ordumuza katılır.',
    perks: [5, 8, 12],
    perk: 'Her sofrada orduya katılan köylü',
  ),
  mill(
    'Değirmen',
    200,
    'Topladığın her ekin için ayrıca altın kazandırır.',
    perks: [4, 6, 8],
    perk: 'Ekin başına ek altın',
  ),
  market(
    'Pazar yeri',
    160,
    'Ürünlerini müşterilere satarsın. Para üstünü doğru verirsen bahşiş de '
        'alırsın.',
    perks: [3, 5, 8],
    perk: 'Doğru para üstü için bahşiş',
  ),
  bakery(
    'Fırın',
    180,
    'Buğdaydan ekmek pişirirsin. Unu doğru ölçersen bir ekmek de fazladan '
        'çıkar.',
    perks: [2, 3, 4],
    perk: 'Her tepside çıkan ekmek',
  ),
  school(
    'Okul',
    220,
    'Burada öğretmen sensin! Köyün çocuklarına takıldıkları konuları '
        'anlatırsın.',
    perks: [8, 12, 16],
    perk: 'Bitirdiğin ders için altın',
  ),
  lab(
    'Laboratuvar',
    240,
    'Gölgeyi, kaldıracı ve yüzen cisimleri kendi elinle denersin. Her '
        'deneyin sonunda bir keşif seni bekler.',
    perks: [6, 9, 12],
    perk: 'Bitirdiğin deney için altın',
  );

  /// Food for one meal.
  static const mealFood = 4;

  static const levels = 3;

  const Building(
    this.label,
    this.price,
    this.purpose, {
    required this.perks,
    required this.perk,
  });

  final String label;
  final int price;
  final String purpose;

  /// What the building gives at each level, and what that number means.
  final List<int> perks;
  final String perk;

  /// Gold to go from [level] to the next one.
  int upgradePrice(int level) => level == 1 ? price : price * 3 ~/ 2;
}

/// Things that are counted, for the badge book.
enum Count {
  right,
  picked,
  sold,
  meals,
  baked,
  lessons,
  drills,
  experiments,
  exams,
  quests,
}

/// First tries at one topic, for the parents' page.
class TopicRecord {
  const TopicRecord({this.right = 0, this.asked = 0});

  final int right;
  final int asked;

  double get share => asked == 0 ? 0 : right / asked;
}

/// A finished Büyük Kuşatma.
class ExamRecord {
  const ExamRecord({
    required this.day,
    required this.grade,
    required this.right,
    required this.total,
  });

  final int day;
  final int grade;
  final int right;
  final int total;
}

/// Everything that is kept when the game closes. Holds no personal data.
class Progress {
  const Progress({
    this.grade,
    this.gold = 0,
    this.army = BattleRules.startingArmy,
    this.castles = const {},
    this.pages = const [],
    this.buildings = const {},
    this.upgrades = const {},
    this.recent = const [],
    this.storySeen = false,
    this.endingsSeen = const {},
    this.muted = false,
    this.farm = const Farm(),
    this.companions = const {},
    this.companion,
    this.wares = const {},
    this.worn = const {},
    this.counts = const {},
    this.topics = const {},
    this.exams = const [],
    this.medalsSeen = const {},
    this.words = const {},
    this.chests = const {},
    this.lockedChests = const {},
    this.read = const {},
    this.gradeSince,
    this.week,
  });

  /// Missing or odd values fall back to those of a new game.
  factory Progress.fromJson(Map<String, Object?> json) {
    final castles = json['castles'];
    final pages = json['pages'];
    final buildings = json['buildings'];
    final recent = json['recent'];
    final endings = json['endings'];
    final grade = json['grade'];
    final companions = json['companions'];
    final wares = json['wares'];
    final worn = json['worn'];
    final counts = json['counts'];
    final topics = json['topics'];
    final exams = json['exams'];
    final seen = json['medals'];
    final owned = {
      if (companions is List)
        for (final companion in Companion.values)
          if (companions.contains(companion.name)) companion,
    };
    return Progress(
      grade: grades.contains(grade)
          ? grade! as int
          // Games saved before the school year was asked were for year five.
          : castles is Map && castles.isNotEmpty
          ? grades.first
          : null,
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
      upgrades: {
        if (json['upgrades'] case final Map<Object?, Object?> upgrades)
          for (final building in Building.values)
            if (_count(upgrades[building.name]) > 0)
              building: min(
                Building.levels - 1,
                _count(upgrades[building.name]),
              ),
      },
      recent: [if (recent is List) ...recent.whereType<bool>()],
      storySeen: json['storySeen'] == true,
      endingsSeen: {
        if (json['endingSeen'] == true) grades.first,
        if (endings is List)
          for (final grade in grades)
            for (final ending in [grade, grade + secondEnding])
              if (endings.contains(ending)) ending,
      },
      muted: json['muted'] == true,
      farm: Farm.fromJson(json['farm']),
      companions: owned,
      companion: owned.where((c) => c.name == json['companion']).firstOrNull,
      wares: {
        if (wares is List)
          for (final ware in Ware.values)
            if (wares.contains(ware.name)) ware,
      },
      worn: {
        if (worn is List && wares is List)
          for (final ware in Ware.values)
            if (worn.contains(ware.name) && wares.contains(ware.name)) ware,
      },
      counts: {
        if (counts is Map)
          for (final count in Count.values)
            if (_count(counts[count.name]) > 0)
              count: _count(counts[count.name]),
      },
      topics: {
        if (topics is Map<String, Object?>)
          for (final MapEntry(:key, :value) in topics.entries)
            if (value case [final int right, final int asked]
                when right >= 0 && asked >= right)
              key: TopicRecord(right: right, asked: asked),
      },
      exams: [
        if (exams is List)
          for (final exam in exams)
            if (exam
                case [
                  final int day,
                  final int grade,
                  final int right,
                  final int total,
                ]
                when total > 0 && right <= total)
              ExamRecord(day: day, grade: grade, right: right, total: total),
      ],
      words: {
        if (json['words'] case final List<Object?> words)
          ...words.whereType<String>(),
      },
      chests: {
        if (json['chests'] case final List<Object?> chests)
          ...chests.whereType<String>(),
      },
      read: {
        if (json['read'] case final List<Object?> read)
          ...read.whereType<String>(),
      },
      gradeSince: json['gradeSince'] is int ? json['gradeSince']! as int : null,
      week: WeekQuest.fromJson(json['week']),
      lockedChests: {
        if (json['lockedChests'] case final Map<String, Object?> locked)
          for (final MapEntry(:key, :value) in locked.entries)
            if (value is int) key: value,
      },
      medalsSeen: {
        if (seen is List)
          for (final medal in Medal.values)
            if (seen.contains(medal.name)) medal,
      },
    );
  }

  /// The school years the game has questions for.
  static const grades = [5, 6, 7, 8];

  /// The player's school year; null until it has been asked.
  final int? grade;
  final int gold;
  final int army;

  /// By castle id. Castles of other school years are kept too.
  final Map<String, CastleProgress> castles;

  /// Missed topics that are not learned yet.
  final List<FoggyPage> pages;
  final Set<Building> buildings;

  /// Levels gained after a building was built.
  final Map<Building, int> upgrades;

  /// The latest first tries, for the quiet difficulty adjustment.
  final List<bool> recent;
  final bool storySeen;

  /// School years whose ending has been shown.
  final Set<int> endingsSeen;

  /// Added to a school year in [endingsSeen] for the end of its second chapter.
  static const secondEnding = 10;
  final bool muted;
  final Farm farm;

  /// Animals that have joined the player, and the one who comes along.
  final Set<Companion> companions;
  final Companion? companion;

  final Set<Ware> wares;

  /// At most one cloak and one banner. Without them the first ones are worn.
  final Set<Ware> worn;
  final Map<Count, int> counts;

  /// By castle id and topic, see [topicKey].
  final Map<String, TopicRecord> topics;

  /// The latest exams, oldest first.
  final List<ExamRecord> exams;

  /// Badges the player has already looked at.
  final Set<Medal> medalsSeen;

  /// Words and sayings that were answered correctly, for the word book.
  final Set<String> words;

  /// Hidden chests that are open, and the day a riddle was missed on others.
  final Set<String> chests;
  final Map<String, int> lockedChests;

  static const chestGold = 25;

  /// Texts of the library that were read, with their questions answered.
  final Set<String> read;

  /// Gold for every question about a text that is right at the first try.
  static const readingGold = 4;

  /// Gold for turning the gears the right number of times.
  static const gearGold = 5;

  /// Villagers who join as well when a meal was shared out right at once.
  static const fairMeal = 2;

  /// The day the school year was chosen or last moved up.
  final int? gradeSince;

  /// The quest of the week, once it has been looked at.
  final WeekQuest? week;

  /// Gold for a conclusion that is right at the first try.
  static const discoveryGold = 3;

  static const _examsKept = 20;

  int countOf(Count count) => counts[count] ?? 0;

  static String topicKey(String castleId, String topic) => '$castleId|$topic';

  TopicRecord topic(String castleId, String topic) =>
      topics[topicKey(castleId, topic)] ?? const TopicRecord();

  Iterable<Medal> get newMedals => Medal.values.where(
    (medal) => medal.isEarned(this) && !medalsSeen.contains(medal),
  );

  Map<Count, int> _counted(Count count) => {
    ...counts,
    count: countOf(count) + 1,
  };

  bool canGet(Ware ware) => !wares.contains(ware) && gold >= ware.price;

  /// Clothes are put on at once.
  Progress get(Ware ware) {
    if (!canGet(ware)) throw StateError('Cannot buy $ware');
    final next = copyWith(gold: gold - ware.price, wares: {...wares, ware});
    return ware.kind == WareKind.decoration ? next : next.wear(ware);
  }

  Progress wear(Ware ware) {
    if (!wares.contains(ware)) throw StateError('$ware is not owned');
    return copyWith(worn: {...takeOff(ware.kind).worn, ware});
  }

  /// Back to the first cloak or banner.
  Progress takeOff(WareKind kind) => copyWith(
    worn: {
      for (final ware in worn)
        if (ware.kind != kind) ware,
    },
  );

  /// Picks up what the animals gave.
  Progress collect(Animal animal, int now) =>
      copyWith(farm: farm.collect(animal, now));

  /// An exam is over. Every right answer is worth some gold.
  Progress finishExam(int right, int total, int today) => copyWith(
    gold: gold + right * BattleRules.examGold,
    counts: _counted(Count.exams),
    exams: [
      ...exams.skip(max(0, exams.length + 1 - _examsKept)),
      ExamRecord(day: today, grade: grade!, right: right, total: total),
    ],
  );

  /// Regions freed in all school years, castles included.
  int get regionsFreed =>
      [for (final castle in castles.values) castle.securedRegions]
          .fold(0, (sum, n) => sum + n);

  Rank get rank => Rank.at(regionsFreed);

  bool canBuy(Animal animal) =>
      farm.pen(animal).count < Pen.limit && gold >= animal.price;

  Progress buy(Animal animal) {
    if (!canBuy(animal)) throw StateError('Cannot buy $animal');
    return copyWith(gold: gold - animal.price, farm: farm.addAnimal(animal));
  }

  bool canAdopt(Companion companion) =>
      !companions.contains(companion) && gold >= companion.price;

  /// A new companion comes along at once.
  Progress adopt(Companion companion) {
    if (!canAdopt(companion)) throw StateError('Cannot adopt $companion');
    return copyWith(
      gold: gold - companion.price,
      companions: {...companions, companion},
      companion: companion,
    );
  }

  /// A sale at the market. The right change earns a tip and a drop of water.
  Progress sell(Map<Good, int> goods, int price, {required bool right}) {
    final sold = farm.sell(goods);
    return copyWith(
      gold: gold + price + (right ? perk(Building.market) : 0),
      farm: right ? sold.addWater() : sold,
      counts: _counted(Count.sold),
    );
  }

  CastleProgress castle(String id) => castles[id] ?? const CastleProgress();

  /// Units open once the barracks stand.
  Set<Unit> get units => {
    for (final unit in Unit.values)
      if (level(Building.barracks) >= barracksFor(unit)) unit,
  };

  /// The level of the barracks a unit needs.
  static int barracksFor(Unit unit) => switch (unit) {
    Unit.archer || Unit.shieldBearer => 1,
    Unit.rider || Unit.healer => 2,
    Unit.engineer => 3,
  };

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

  /// 0 when it is not built, else 1 to [Building.levels].
  int level(Building building) =>
      buildings.contains(building) ? 1 + (upgrades[building] ?? 0) : 0;

  /// What a building gives now; 0 when it is not built.
  int perk(Building building) =>
      level(building) == 0 ? 0 : building.perks[level(building) - 1];

  bool canUpgrade(Building building) {
    final now = level(building);
    return now > 0 &&
        now < Building.levels &&
        gold >= building.upgradePrice(now);
  }

  Progress upgrade(Building building) {
    if (!canUpgrade(building)) throw StateError('Cannot upgrade $building');
    final now = level(building);
    return copyWith(
      gold: gold - building.upgradePrice(now),
      upgrades: {...upgrades, building: now},
    );
  }

  bool get canBake => buildings.contains(Building.bakery) && farm.canBake;

  /// Loaves out of the oven, one more when the flour was right at once.
  int loaves({required bool right}) => perk(Building.bakery) + (right ? 1 : 0);

  Progress bake({required bool right}) {
    if (!canBake) throw StateError('Nothing can be baked');
    final baked = farm.bake(loaves(right: right));
    return copyWith(
      farm: right ? baked.addWater() : baked,
      counts: _counted(Count.baked),
    );
  }

  /// A text was read. It pays only the first time.
  Progress finishReading(String id, int right) => read.contains(id)
      ? this
      : copyWith(gold: gold + right * readingGold, read: {...read, id});

  /// A round at the shooting range, with a coin for every first shot that hit.
  Progress finishDrill(int hits) =>
      copyWith(gold: gold + hits, counts: _counted(Count.drills));

  Progress finishExperiment({required bool right}) => copyWith(
    gold: gold + perk(Building.lab) + (right ? discoveryGold : 0),
    counts: _counted(Count.experiments),
  );

  /// A round of training. It pays less than an exam, and has no end.
  Progress finishTraining(int right) => copyWith(gold: gold + right);

  /// The school year starts anew each summer. The first of July lies safely
  /// between the last school day and the first.
  static int schoolYear(int day) {
    final date = DateTime.utc(1970).add(Duration(days: day));
    return date.month >= DateTime.july ? date.year : date.year - 1;
  }

  /// The school year the player should be in on [today]. Year eight is the last
  /// one the game has.
  int gradeOn(int today) {
    final since = gradeSince;
    final passed = since == null
        ? 0
        : max(0, schoolYear(today) - schoolYear(since));
    return min(grades.last, grade! + passed);
  }

  Progress inGrade(int grade, int today) =>
      copyWith(grade: grade, gradeSince: today);

  Progress startWeek(int today) => WeekQuest.numberOf(today) == week?.number
      ? this
      : copyWith(week: WeekQuest.start(this, today));

  /// The prize of a finished week, once.
  Progress claimWeek() {
    final now = week;
    if (now == null || now.claimed || !now.isDone(this)) {
      throw StateError('Nothing to claim');
    }
    return copyWith(
      gold: gold + WeekQuest.gold,
      farm: farm.addCrate(),
      counts: _counted(Count.quests),
      week: now.claim(),
    );
  }

  Progress turnGears({required bool right}) =>
      copyWith(gold: gold + (right ? gearGold : 1));

  /// A lesson is over. Every question explained without a slip earns more.
  Progress finishLesson(int clean) => copyWith(
    gold: gold + perk(Building.school) + 2 * clean,
    counts: _counted(Count.lessons),
  );

  /// Picks a ripe plant. The mill turns part of it into gold.
  Progress pick(int bed, int now) => copyWith(
    farm: farm.pick(bed, now),
    counts: _counted(Count.picked),
    gold: gold + perk(Building.mill),
  );

  bool get canServe =>
      buildings.contains(Building.canteen) && farm.food >= Building.mealFood;

  /// A meal for everyone. Villagers who have eaten join the army.
  Progress serve({bool right = false}) {
    if (!canServe) throw StateError('No meal can be served');
    return copyWith(
      farm: farm.eat(Building.mealFood),
      counts: _counted(Count.meals),
      army: army + perk(Building.canteen) + (right ? fairMeal : 0),
    );
  }

  /// One question of a village job. It is not part of any siege.
  Battle startJob(Castle castle) => Battle(
    castle: castle,
    gold: gold,
    army: army,
    securedRegions: BattleRules.pathLength + 1,
    recent: recent,
  );

  /// One question of an exam, on a given topic.
  Battle startExamQuestion(Castle castle, String topic, {Random? random}) =>
      Battle(
        random: random,
        castle: castle,
        gold: gold,
        army: army,
        securedRegions: BattleRules.pathLength + 1,
        dueTopics: [topic],
      );

  /// A single riddle, outside any siege.
  Battle startRiddle(Castle castle) => Battle(
    castle: castle,
    gold: gold,
    army: army,
    securedRegions: BattleRules.pathLength + 1,
    siege: const Siege(
      regions: BattleRules.pathLength,
      hits: BattleRules.giantRiddles - 1,
    ),
  )..openGate();

  /// A missed riddle can be tried again the next day.
  bool canTryChest(String id, int today) =>
      !chests.contains(id) && lockedChests[id] != today;

  Progress openChest(String id) => chests.contains(id)
      ? this
      : copyWith(
          gold: gold + chestGold,
          farm: farm.addCrate(),
          chests: {...chests, id},
        );

  Progress missChest(String id, int today) =>
      copyWith(lockedChests: {...lockedChests, id: today});

  /// The reward for finishing all questions of a job, right or wrong.
  Progress finishJob() =>
      copyWith(gold: gold + BattleRules.jobGold, farm: farm.addCrate());

  /// A battle that continues from here.
  Battle startBattle(Castle castle, int today) => Battle(
    castle: castle,
    gold: gold,
    army: army,
    securedRegions: this.castle(castle.id).securedRegions,
    siege: this.castle(castle.id).siege,
    units: units,
    dueTopics: dueTopics(castle.id, today),
    recent: recent,
    companion: companion,
    extraRecruits: perk(Building.barracks),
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
    int? grade,
    int? gold,
    int? army,
    Map<String, CastleProgress>? castles,
    List<FoggyPage>? pages,
    Set<Building>? buildings,
    Map<Building, int>? upgrades,
    List<bool>? recent,
    bool? storySeen,
    Set<int>? endingsSeen,
    bool? muted,
    Farm? farm,
    Set<Companion>? companions,
    Companion? companion,
    Set<Ware>? wares,
    Set<Ware>? worn,
    Map<Count, int>? counts,
    Map<String, TopicRecord>? topics,
    List<ExamRecord>? exams,
    Set<Medal>? medalsSeen,
    Set<String>? words,
    Set<String>? chests,
    Map<String, int>? lockedChests,
    Set<String>? read,
    int? gradeSince,
    WeekQuest? week,
  }) => Progress(
    grade: grade ?? this.grade,
    gold: gold ?? this.gold,
    army: army ?? this.army,
    castles: castles ?? this.castles,
    pages: pages ?? this.pages,
    buildings: buildings ?? this.buildings,
    upgrades: upgrades ?? this.upgrades,
    recent: recent ?? this.recent,
    storySeen: storySeen ?? this.storySeen,
    endingsSeen: endingsSeen ?? this.endingsSeen,
    muted: muted ?? this.muted,
    farm: farm ?? this.farm,
    companions: companions ?? this.companions,
    companion: companion ?? this.companion,
    wares: wares ?? this.wares,
    worn: worn ?? this.worn,
    counts: counts ?? this.counts,
    topics: topics ?? this.topics,
    exams: exams ?? this.exams,
    medalsSeen: medalsSeen ?? this.medalsSeen,
    words: words ?? this.words,
    chests: chests ?? this.chests,
    lockedChests: lockedChests ?? this.lockedChests,
    read: read ?? this.read,
    gradeSince: gradeSince ?? this.gradeSince,
    week: week ?? this.week,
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
    final home = topic == null ? id : battle.castle.homeOf(topic);
    final index = pages.indexWhere(
      (p) => p.castleId == home && p.topic == topic,
    );
    final page = index == -1 ? null : pages[index];

    if (topic != null && result == AnswerResult.failed) {
      final missed = FoggyPage(
        castleId: home,
        topic: topic,
        due: today + 1,
        lostGold: (page?.lostGold ?? 0) + 2 * BattleRules.wrongAnswerGold,
        lastRight: page?.lastRight,
      );
      page == null ? pages.add(missed) : pages[index] = missed;
    } else if (page != null &&
        result == AnswerResult.correct &&
        page.due <= today) {
      final bonus = practice ? perk(Building.library) : 0;
      if (page.lastRight != null && page.lastRight != today) {
        pages.removeAt(index);
        battle.reward(page.topic, page.lostGold + bonus);
      } else {
        pages[index] = FoggyPage(
          castleId: home,
          topic: page.topic,
          due: today + 2,
          lostGold: page.lostGold,
          lastRight: today,
        );
      }
    }

    var farm = this.farm;
    // Every correct answer is water for the field, and the plane brings seeds
    // for every freed region.
    if (result == AnswerResult.correct) farm = farm.addWater();
    if (!practice && battle.steps > castle(id).siege.regions) {
      farm = farm.addCrate();
    }

    // Only first tries tell how well a topic is known.
    final first =
        result == AnswerResult.hint && battle.slips == 1 ||
        result == AnswerResult.correct && battle.slips == 0;
    final record = topic == null ? null : this.topic(home, topic);

    final word = battle.question?.word;

    final next = copyWith(
      words: result == AnswerResult.correct && word != null
          ? {...words, word}
          : null,
      counts: result == AnswerResult.correct ? _counted(Count.right) : null,
      topics: record == null || !first
          ? null
          : {
              ...topics,
              topicKey(home, topic!): TopicRecord(
                right: record.right + (result == AnswerResult.correct ? 1 : 0),
                asked: record.asked + 1,
              ),
            },
      farm: farm,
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
          siege: battle.siege,
        ),
      },
    );
  }

  /// A new game. Settings and the school year stay as they are.
  Progress restarted() =>
      Progress(grade: grade, gradeSince: gradeSince, muted: muted);

  Map<String, Object?> toJson() => {
    'version': 1,
    'grade': ?grade,
    'gradeSince': ?gradeSince,
    'week': ?week?.toJson(),
    'gold': gold,
    'army': army,
    'castles': {
      for (final MapEntry(:key, :value) in castles.entries) key: value.toJson(),
    },
    'pages': [for (final page in pages) page.toJson()],
    'buildings': [for (final building in buildings) building.name],
    'upgrades': {
      for (final MapEntry(:key, :value) in upgrades.entries) key.name: value,
    },
    'recent': recent,
    'storySeen': storySeen,
    'endings': [...endingsSeen],
    'muted': muted,
    'farm': farm.toJson(),
    'companions': [for (final companion in companions) companion.name],
    'companion': ?companion?.name,
    'wares': [
      for (final ware in Ware.values)
        if (wares.contains(ware)) ware.name,
    ],
    'worn': [
      for (final ware in Ware.values)
        if (worn.contains(ware)) ware.name,
    ],
    'counts': {
      for (final MapEntry(:key, :value) in counts.entries) key.name: value,
    },
    'topics': {
      for (final MapEntry(:key, :value) in topics.entries)
        key: [value.right, value.asked],
    },
    'exams': [
      for (final exam in exams) [exam.day, exam.grade, exam.right, exam.total],
    ],
    'words': [...words],
    'chests': [...chests],
    'lockedChests': lockedChests,
    'read': [...read],
    'medals': [
      for (final medal in Medal.values)
        if (medalsSeen.contains(medal)) medal.name,
    ],
  };
}

/// Days since 1970 on the device's own calendar.
int dayNumber(DateTime time) =>
    DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

int _count(Object? value) => value is int && value > 0 ? value : 0;
