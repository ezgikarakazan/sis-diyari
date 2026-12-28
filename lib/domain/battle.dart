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
}

enum BattlePhase { choosing, answering, solution, won, lost }

enum AnswerResult { correct, hint, failed }

/// A single castle battle, independent of the UI.
class Battle {
  Battle({
    required this.castle,
    required int gold,
    int army = BattleRules.startingArmy,
    int securedRegions = 0,
    Random? random,
  }) : _gold = gold,
       _army = army, // ignore: prefer_initializing_formals
       _secured = securedRegions,
       _startGold = gold,
       _random = random ?? Random();

  final Castle castle;
  final Random _random;
  final int _startGold;

  int _gold;
  int _army;
  int _secured;
  int _steps = 0;
  int _shields = BattleRules.startingShields;
  int _asked = 0;
  BattlePhase _phase = BattlePhase.choosing;
  Difficulty? _difficulty;
  QuestionTemplate? _template;
  Question? _question;
  final Set<String> _wrongChoices = {};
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
  Set<String> get wrongChoices => Set.unmodifiable(_wrongChoices);

  /// Topics that will become foggy pages in the library.
  Set<String> get foggyTopics => Set.unmodifiable(_foggyTopics);

  /// Each remaining shield is a star. Every question missed twice costs a
  /// shield, so three stars mean no foggy pages were left behind.
  int get stars => _phase == BattlePhase.won ? _shields : 0;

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

  AnswerResult answer(String choice) {
    _expect(
      _phase == BattlePhase.answering &&
          (_question!.lock || _question!.choices.contains(choice)) &&
          !_wrongChoices.contains(choice),
    );

    if (choice == _question!.answer) {
      _advance();
      return AnswerResult.correct;
    }

    _gold = max(0, _gold - BattleRules.wrongAnswerGold);
    _wrongChoices.add(choice);
    if (_wrongChoices.length == 1) return AnswerResult.hint;

    _shields--;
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

  void _ask(Question Function(Random) build) {
    var question = build(_random);
    for (var i = 0; i < 20 && _seenPrompts.contains(_key(question)); i++) {
      question = build(_random);
    }
    _seenPrompts.add(_key(question));
    _question = question;
    _wrongChoices.clear();
    _asked++;
    _phase = BattlePhase.answering;
  }

  String _key(Question q) => '${q.scene}|${q.prompt}';

  T _any<T>(List<T> items) => items[_random.nextInt(items.length)];

  void _expect(bool condition) {
    if (!condition) throw StateError('This move is not allowed now: $_phase');
  }
}
