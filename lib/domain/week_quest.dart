import 'dart:math';

import 'progress.dart';

/// Something to do within a week.
enum Goal {
  answers('30 doğru cevap ver', 30, _answers),
  exam('Büyük Kuşatma’yı bitir', 1, _exams),
  regions('3 bölge kurtar', 3, _regions),
  harvest('6 ekin topla', 6, _picked),
  lessons('Okulda 2 ders ver', 2, _lessons, Building.school),
  sales('Pazarda 4 satış yap', 4, _sold, Building.market),
  drills('Kışlada 2 talim bitir', 2, _drills, Building.barracks),
  baking('2 tepsi ekmek pişir', 2, _baked, Building.bakery),
  experiments('2 deney yap', 2, _experiments, Building.lab);

  const Goal(this.label, this.target, this.count, [this.needs]);

  final String label;
  final int target;
  final int Function(Progress) count;

  /// Only asked of players who have this building.
  final Building? needs;
}

int _answers(Progress p) => p.countOf(Count.right);
int _exams(Progress p) => p.countOf(Count.exams);
int _regions(Progress p) => p.regionsFreed;
int _picked(Progress p) => p.countOf(Count.picked);
int _lessons(Progress p) => p.countOf(Count.lessons);
int _sold(Progress p) => p.countOf(Count.sold);
int _drills(Progress p) => p.countOf(Count.drills);
int _baked(Progress p) => p.countOf(Count.baked);
int _experiments(Progress p) => p.countOf(Count.experiments);

/// Three goals from Monday to Sunday. A week that is missed costs nothing.
class WeekQuest {
  const WeekQuest({
    required this.number,
    required this.starts,
    this.claimed = false,
  });

  /// Goals that the player can reach are drawn for the week. Answers are always
  /// among them, so there is something to learn every week.
  factory WeekQuest.start(Progress progress, int today) {
    final number = numberOf(today);
    final open = [
      for (final goal in Goal.values)
        if (goal != Goal.answers &&
            (goal.needs == null || progress.buildings.contains(goal.needs)) &&
            // Whoever has freed the whole year has no regions left.
            (goal != Goal.regions || progress.regionsFreed < _fewRegions))
          goal,
    ]..shuffle(Random(number));
    return WeekQuest(
      number: number,
      starts: {
        for (final goal in [Goal.answers, ...open.take(2)])
          goal: goal.count(progress),
      },
    );
  }

  static WeekQuest? fromJson(Object? json) {
    if (json case {
      'number': final int number,
      'starts': final Map<String, Object?> starts,
    }) {
      return WeekQuest(
        number: number,
        claimed: json['claimed'] == true,
        starts: {
          for (final goal in Goal.values)
            if (starts[goal.name] case final int start) goal: start,
        },
      );
    }
    return null;
  }

  static const gold = 60;

  /// Four castles with eight regions and a gate each.
  static const _fewRegions = 30;

  /// Weeks since 1970, from Monday on. Day 0 was a Thursday.
  static int numberOf(int day) => (day + 3) ~/ 7;

  /// Days until the next quest, this one included.
  static int daysLeft(int day) => 7 - (day + 3) % 7;

  final int number;

  /// The goals, with what was counted when the week began.
  final Map<Goal, int> starts;
  final bool claimed;

  int reached(Goal goal, Progress progress) =>
      (goal.count(progress) - starts[goal]!).clamp(0, goal.target);

  bool isDone(Progress progress) =>
      starts.keys.every((goal) => reached(goal, progress) == goal.target);

  WeekQuest claim() => WeekQuest(number: number, starts: starts, claimed: true);

  Map<String, Object?> toJson() => {
    'number': number,
    'claimed': claimed,
    'starts': {
      for (final MapEntry(:key, :value) in starts.entries) key.name: value,
    },
  };
}
