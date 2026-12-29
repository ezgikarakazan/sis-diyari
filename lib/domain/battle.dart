import 'dart:math';

import 'companion.dart';
import 'question.dart';

/// Game balance is tuned here.
abstract final class BattleRules {
  static const pathLength = 8;
  static const startingShields = 3;
  static const wrongAnswerGold = 1;

  /// How much fog a correct second try takes from the guardian.
  static const secondChancePower = 1;
  static const regionGold = 15;
  static const riddleGold = 30;

  /// The fog around each region's guardian. A medium question clears 3, so a
  /// region takes about five or six questions and the last one eight.
  static const guardians = [15, 15, 15, 15, 18, 18, 18, 24];

  /// The giant at the gate falls after this many riddles.
  static const giantRiddles = 3;

  /// Up to this many questions missed twice still earn three or two stars.
  static const missesForThreeStars = 5;
  static const missesForTwoStars = 12;

  /// The army starts with this many villagers from the last camp.
  static const startingArmy = 10;

  /// Villagers who join the army from each freed region.
  static const recruitsPerRegion = 10;

  /// A missed topic comes back after this many other questions.
  static const questionsBeforeRepeat = 3;

  /// Extra gold for clearing a page in the library.
  static const libraryGold = 10;

  /// A village job: its questions, and the gold for finishing it.
  static const jobQuestions = [
    Difficulty.easy,
    Difficulty.medium,
    Difficulty.hard,
  ];
  static const jobGold = 5;

  /// Gold for every question that is right at the first try in an exam.
  static const examGold = 3;

  /// How many recent answers the quiet difficulty adjustment looks at.
  static const recentAnswers = 5;
}

enum BattlePhase { choosing, answering, solution, won, lost }

enum AnswerResult { correct, hint, failed }

/// Helpers from the army. Each can be used once in every region.
enum Unit {
  archer('Okçu', 'Yanlış bir şıkkı eler'),
  shieldBearer('Kalkancı', 'Bir kalkan ekler'),
  rider('Atlı', 'Doğru cevabın fazladan sis dağıtır'),
  healer('Şifacı', 'Yanlış cevabını siler, altınını geri verir'),
  engineer('Mühendis', 'Soruyu başka bir soruyla değiştirir');

  /// Fog a rider adds to a right answer.
  static const riderPower = 3;

  const Unit(this.label, this.power);

  final String label;
  final String power;
}

/// How far a siege has come, so it can go on another day.
class Siege {
  const Siege({
    this.regions = 0,
    this.hits = 0,
    this.shields = BattleRules.startingShields,
    this.missed = 0,
  });

  /// Regions freed so far.
  final int regions;

  /// Fog already taken from the guardian of the next region.
  final int hits;
  final int shields;

  /// Questions missed twice since the siege began.
  final int missed;

  bool get started => regions > 0 || hits > 0 || missed > 0;
}

/// A single castle battle, independent of the UI.
///
/// Every region has a guardian made of fog. Each correct answer takes some of
/// the fog away; when none is left, the army charges and the region is free.
class Battle {
  Battle({
    required this.castle,
    required int gold,
    int army = BattleRules.startingArmy,
    int securedRegions = 0,
    Siege siege = const Siege(),
    Set<Unit> units = const {},
    List<String> dueTopics = const [],
    List<bool> recent = const [],
    this.companion,
    this.extraRecruits = 0,
    Random? random,
  }) : _gold = gold,
       // ignore: prefer_initializing_formals
       _army = army,
       _secured = securedRegions,
       _startGold = gold,
       _steps = min(siege.regions, BattleRules.pathLength),
       _hits = siege.hits,
       _shields = siege.shields,
       _missed = siege.missed,
       _allUnits = {...units},
       _units = {...units},
       _recent = [...recent],
       _random = random ?? Random() {
    // Topics from earlier days are mixed in, one every other question.
    for (final (i, topic) in dueTopics.indexed) {
      _repeats.add((topic: topic, dueAt: 1 + i * 2));
    }
  }

  final Castle castle;

  /// The animal at the commander's side, who helps a little.
  final Companion? companion;

  /// Soldiers a better barracks adds in every freed region.
  final int extraRecruits;
  final Random _random;
  final int _startGold;
  final Set<Unit> _allUnits;
  final Set<Unit> _units;
  final List<bool> _recent;

  int _gold;
  int _army;
  int _secured;
  int _steps;
  int _hits;
  int _shields;
  int _missed;
  int _asked = 0;
  int _slips = 0;
  bool _riding = false;
  BattlePhase _phase = BattlePhase.choosing;
  Difficulty? _difficulty;
  QuestionTemplate? _template;
  Question? _question;
  String? _learned;
  final Set<String> _wrongChoices = {};
  final Set<String> _removedChoices = {};
  final Set<String> _seenPrompts = {};
  final Set<String> _foggyTopics = {};
  final List<({String topic, int dueAt})> _repeats = [];

  int get gold => _gold;
  int get goldChange => _gold - _startGold;
  int get steps => _steps;

  /// The fog this region's guardian started with, and what is left of it.
  int get guardian =>
      atGate ? BattleRules.giantRiddles : BattleRules.guardians[_steps];
  int get guardianLeft => max(0, guardian - _hits);

  /// Where to continue from next time. A castle that is won starts over.
  Siege get siege => _phase == BattlePhase.won
      ? const Siege()
      : _shields == 0
      ? Siege(regions: _steps, missed: _missed)
      : Siege(regions: _steps, hits: _hits, shields: _shields, missed: _missed);

  /// The number of soldiers never goes down.
  int get army => _army;

  /// How many regions have ever sent villagers to the army, castle included.
  /// Freeing the same region again does not recruit them twice.
  int get securedRegions => _secured;
  int get shields => _shields;
  BattlePhase get phase => _phase;
  Question? get question => _question;
  Difficulty? get difficulty => _difficulty;
  String? get topic => _template?.topic;
  bool get atGate => _steps >= BattleRules.pathLength;
  bool get hintVisible => _phase == BattlePhase.answering && _slips > 0;

  /// Wrong answers given to the current question.
  int get slips => _slips;

  /// Answers that can no longer be given: tried, or removed by the archers.
  Set<String> get wrongChoices => {..._wrongChoices, ..._removedChoices};

  /// Units that have not been used yet.
  Set<Unit> get units => Set.unmodifiable(_units);

  /// The latest first tries, oldest first.
  List<bool> get recent => List.unmodifiable(_recent);

  /// Topics that will become foggy pages in the library.
  Set<String> get foggyTopics => Set.unmodifiable(_foggyTopics);

  /// A topic the player has just learned for good, if any.
  String? get learnedTopic => _learned;

  /// A win always earns at least one star.
  int get stars => _phase != BattlePhase.won
      ? 0
      : _missed <= BattleRules.missesForThreeStars
      ? 3
      : _missed <= BattleRules.missesForTwoStars
      ? 2
      : 1;

  void choose(Difficulty difficulty) {
    _expect(_phase == BattlePhase.choosing && !atGate);
    _difficulty = difficulty;
    _template = _pickTemplate(difficulty);
    _ask(_template!.build);
  }

  void openGate() {
    _expect(_phase == BattlePhase.choosing && atGate);
    _difficulty = null;
    _template = null;
    _ask(castle.riddle);
  }

  /// Whether a unit can help right now.
  bool canUse(Unit unit) =>
      _units.contains(unit) &&
      switch (unit) {
        Unit.archer =>
          _phase == BattlePhase.answering &&
              _question!.chosen &&
              _question!.choices.length - wrongChoices.length > 2,
        Unit.shieldBearer =>
          _phase == BattlePhase.answering || _phase == BattlePhase.choosing,
        Unit.rider => _phase == BattlePhase.answering && !atGate,
        Unit.healer =>
          _phase == BattlePhase.answering && _wrongChoices.isNotEmpty,
        Unit.engineer => _phase == BattlePhase.answering && _slips == 0,
      };

  void use(Unit unit) {
    _expect(canUse(unit));
    _units.remove(unit);
    switch (unit) {
      case Unit.archer:
        _removedChoices.add(
          _any([
            for (final choice in _question!.choices)
              if (choice != _question!.answer && !wrongChoices.contains(choice))
                choice,
          ]),
        );
      case Unit.shieldBearer:
        _shields++;
      case Unit.rider:
        _riding = true;
      case Unit.healer:
        // The wrong answer stays crossed out, but costs nothing any more.
        _removedChoices.addAll(_wrongChoices);
        _wrongChoices.clear();
        _gold += BattleRules.wrongAnswerGold;
      case Unit.engineer:
        _ask(_template?.build ?? castle.riddle);
    }
  }

  AnswerResult answer(String choice) {
    final question = _question!;
    _expect(
      _phase == BattlePhase.answering &&
          (!question.chosen || question.choices.contains(choice)) &&
          !wrongChoices.contains(choice),
    );
    _learned = null;
    if (_slips == 0) _remember(choice == question.answer);

    if (choice == question.answer) {
      _advance();
      return AnswerResult.correct;
    }

    if (companion != Companion.owl || _wrongChoices.isNotEmpty) {
      _gold = max(0, _gold - BattleRules.wrongAnswerGold);
    }
    _wrongChoices.add(choice);
    _slips++;
    if (_wrongChoices.length == 1) return AnswerResult.hint;

    _shields--;
    _missed++;
    _phase = BattlePhase.solution;
    if (_template case final template?) {
      _foggyTopics.add(template.topic);
      _repeats.add((
        topic: template.topic,
        dueAt: _asked + BattleRules.questionsBeforeRepeat + 1,
      ));
    }
    return AnswerResult.failed;
  }

  /// Returns to the battle, or retreats, once the solution has been read.
  void continueAfterSolution() {
    _expect(_phase == BattlePhase.solution);
    _phase = _shields > 0 ? BattlePhase.choosing : BattlePhase.lost;
  }

  /// Tries again after a retreat. Freed regions stay free, but the guardian has
  /// gathered its fog again.
  void regroup() {
    _expect(_phase == BattlePhase.lost);
    _hits = 0;
    _rest();
    _phase = BattlePhase.choosing;
  }

  void _rest() {
    _shields = BattleRules.startingShields;
    _units
      ..clear()
      ..addAll(_allUnits);
  }

  /// Gives back gold for a topic that is now learned.
  void reward(String topic, int gold) {
    _learned = topic;
    _gold += gold;
  }

  void _remember(bool correct) {
    _recent.add(correct);
    if (_recent.length > BattleRules.recentAnswers) _recent.removeAt(0);
  }

  void _advance() {
    final difficulty = _difficulty;
    if (difficulty == null) {
      _hits++;
      if (guardianLeft > 0) {
        _phase = BattlePhase.choosing;
        return;
      }
      _gold += BattleRules.riddleGold;
      if (_secured <= BattleRules.pathLength) {
        _army += castle.villagers;
        _secured = BattleRules.pathLength + 1;
      }
      _phase = BattlePhase.won;
      return;
    }
    _gold += difficulty.gold;
    _phase = BattlePhase.choosing;
    if (atGate) return;
    _hits += _wrongChoices.isEmpty
        ? difficulty.power
        : BattleRules.secondChancePower;
    if (_riding) _hits += Unit.riderPower;
    if (guardianLeft > 0) return;
    _steps++;
    _hits = 0;
    _gold += BattleRules.regionGold;
    if (companion == Companion.fox) _gold += Companion.foxGold;
    _rest();
    if (_steps > _secured) {
      _army += BattleRules.recruitsPerRegion + extraRecruits;
      _secured = _steps;
    }
  }

  QuestionTemplate _pickTemplate(Difficulty difficulty) {
    final pool = castle.templates
        .where((t) => t.difficulty == difficulty)
        .toList();
    final due = _repeats.indexWhere(
      (r) => r.dueAt <= _asked + 1 && pool.any((t) => t.topic == r.topic),
    );
    if (due != -1) {
      final topic = _repeats.removeAt(due).topic;
      return _any(pool.where((t) => t.topic == topic).toList());
    }
    // Do not bring a waiting topic back early or repeat a template in a row.
    final waiting = _repeats.map((r) => r.topic).toSet();
    final fresh = pool
        .where((t) => !waiting.contains(t.topic) && t.id != _template?.id)
        .toList();
    return _any(fresh.isEmpty ? pool : fresh);
  }

  /// 1 when the last answers went well, -1 when they were a struggle.
  int get _form {
    if (_recent.length < BattleRules.recentAnswers) return 0;
    final right = _recent.where((correct) => correct).length;
    return right >= 4
        ? 1
        : right <= 2
        ? -1
        : 0;
  }

  void _ask(Question Function(Random) build) {
    Question fresh() {
      var question = build(_random);
      for (var i = 0; i < 20 && _seenPrompts.contains(_key(question)); i++) {
        question = build(_random);
      }
      return question;
    }

    var question = fresh();
    // Quietly lean towards harder or easier questions of the same kind.
    if (_form != 0) {
      for (var i = 0; i < 3; i++) {
        final other = fresh();
        if ((other.effort - question.effort) * _form > 0) question = other;
      }
    }
    _seenPrompts.add(_key(question));
    _question = question;
    _wrongChoices.clear();
    _removedChoices.clear();
    _slips = 0;
    _riding = false;
    _asked++;
    _phase = BattlePhase.answering;
  }

  String _key(Question q) => '${q.scene}|${q.prompt}|${q.answer}';

  T _any<T>(List<T> items) => items[_random.nextInt(items.length)];

  void _expect(bool condition) {
    if (!condition) throw StateError('This move is not allowed now: $_phase');
  }
}
