import 'dart:math';

import 'question.dart';

/// Game balance is tuned here.
abstract final class BattleRules {
  static const pathLength = 8;
  static const startingShields = 3;
  static const wrongAnswerGold = 1;
  static const secondChanceSteps = 1;
  static const riddleGold = 30;

  /// The army starts with this many villagers from the last camp.
  static const startingArmy = 10;

  /// Villagers who join the army from each freed region.
  static const recruitsPerRegion = 10;

  /// A missed topic comes back after this many other questions.
  static const questionsBeforeRepeat = 3;

  /// Extra gold for clearing a page in the library.
  static const libraryGold = 10;

  /// How many recent answers the quiet difficulty adjustment looks at.
  static const recentAnswers = 5;
}

enum BattlePhase { choosing, answering, solution, won, lost }

enum AnswerResult { correct, hint, failed }

/// Helpers from the army. Each can be used once per battle.
enum Unit {
  archer('Okçu', 'Yanlış bir şıkkı eler'),
  shieldBearer('Kalkancı', 'Bir kalkan ekler');

  const Unit(this.label, this.power);

  final String label;
  final String power;
}

/// A single castle battle, independent of the UI.
class Battle {
  Battle({
    required this.castle,
    required int gold,
    int army = BattleRules.startingArmy,
    int securedRegions = 0,
    Set<Unit> units = const {},
    List<String> dueTopics = const [],
    List<bool> recent = const [],
    Random? random,
  }) : _gold = gold,
       // ignore: prefer_initializing_formals
       _army = army,
       _secured = securedRegions,
       _startGold = gold,
       _units = {...units},
       _recent = [...recent],
       _random = random ?? Random() {
    // Topics from earlier days are mixed in, one every other question.
    for (final (i, topic) in dueTopics.indexed) {
      _repeats.add((topic: topic, dueAt: 1 + i * 2));
    }
  }

  final Castle castle;
  final Random _random;
  final int _startGold;
  final Set<Unit> _units;
  final List<bool> _recent;

  int _gold;
  int _army;
  int _secured;
  int _steps = 0;
  int _shields = BattleRules.startingShields;
  int _missed = 0;
  int _asked = 0;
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
  bool get hintVisible =>
      _phase == BattlePhase.answering && _wrongChoices.isNotEmpty;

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

  /// Every question missed twice costs a star, but a win always earns one.
  int get stars => _phase == BattlePhase.won
      ? max(1, BattleRules.startingShields - _missed)
      : 0;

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
    if (_wrongChoices.isEmpty) _remember(choice == question.answer);

    if (choice == question.answer) {
      _advance();
      return AnswerResult.correct;
    }

    _gold = max(0, _gold - BattleRules.wrongAnswerGold);
    _wrongChoices.add(choice);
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

  /// Returns to the battle, or to camp, once the solution has been read.
  void continueAfterSolution() {
    _expect(_phase == BattlePhase.solution);
    _phase = _shields > 0 ? BattlePhase.choosing : BattlePhase.lost;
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
      _gold += BattleRules.riddleGold;
      if (_secured <= BattleRules.pathLength) {
        _army += castle.villagers;
        _secured = BattleRules.pathLength + 1;
      }
      _phase = BattlePhase.won;
      return;
    }
    final earned = _wrongChoices.isEmpty
        ? difficulty.steps
        : BattleRules.secondChanceSteps;
    _gold += difficulty.gold;
    _steps = min(BattleRules.pathLength, _steps + earned);
    if (_steps > _secured) {
      _army += (_steps - _secured) * BattleRules.recruitsPerRegion;
      _secured = _steps;
    }
    _phase = BattlePhase.choosing;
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
    _asked++;
    _phase = BattlePhase.answering;
  }

  String _key(Question q) => '${q.scene}|${q.prompt}|${q.answer}';

  T _any<T>(List<T> items) => items[_random.nextInt(items.length)];

  void _expect(bool condition) {
    if (!condition) throw StateError('This move is not allowed now: $_phase');
  }
}
