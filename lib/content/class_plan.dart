import 'dart:math';

import '../domain/progress.dart';
import '../domain/question.dart';
import 'lessons.dart';

/// A test a teacher puts together for a class. It travels as a short code that
/// is read out or written on the board, so no account or server is needed. The
/// same code gives the same questions on every device.
class ClassPlan {
  const ClassPlan({
    required this.grade,
    required this.topics,
    required this.count,
    required this.seed,
  });

  final int grade;

  /// Indexes into [allTopicsOf] for [grade]. Codes depend on that order, so new
  /// topics may only be added at the end.
  final Set<int> topics;

  /// How many questions, one of [counts].
  final int count;

  /// Below [seeds]. Another seed gives other questions on the same topics.
  final int seed;

  static const counts = [6, 12, 18];
  static const seeds = 16;
  static const _bits = 21;
  static const _topicSpace = 1 << _bits;

  /// Letters and digits that are hard to mistake for each other. A prime number
  /// of them, so the last letter catches every single slip.
  static const letters = 'ABCDEFGHJKLMNPRSTUVYZ23456789';
  static const length = 7;

  static int _check(List<int> digits) {
    var sum = 0;
    for (final (i, digit) in digits.indexed) {
      sum += digit * (i + 2);
    }
    return sum % letters.length;
  }

  String get code {
    // Plain arithmetic, because bit shifts stop at 32 bits in a browser.
    var value = grade - Progress.grades.first;
    value = value * counts.length + counts.indexOf(count);
    value = value * seeds + seed;
    value = value * _topicSpace + topics.fold(0, (sum, i) => sum + (1 << i));
    final digits = <int>[];
    for (var i = 0; i < length - 1; i++) {
      digits.add(value % letters.length);
      value ~/= letters.length;
    }
    return [...digits, _check(digits)].map((d) => letters[d]).join();
  }

  /// Null when [code] is not one a teacher can have been given.
  static ClassPlan? read(String code) {
    final digits = [for (final c in code.split('')) letters.indexOf(c)];
    if (digits.length != length || digits.contains(-1)) return null;
    final check = digits.removeLast();
    if (check != _check(digits)) return null;
    var value = digits.reversed.fold(0, (v, d) => v * letters.length + d);
    int take(int space) {
      final part = value % space;
      value ~/= space;
      return part;
    }

    final mask = take(_topicSpace);
    final seed = take(seeds);
    final count = counts[take(counts.length)];
    if (value >= Progress.grades.length) return null;
    final grade = Progress.grades.elementAt(value);
    final topics = {
      for (var i = 0; i < _bits; i++)
        if (mask & (1 << i) != 0) i,
    };
    if (topics.isEmpty || topics.any((i) => i >= allTopicsOf(grade).length)) {
      return null;
    }
    return ClassPlan(grade: grade, topics: topics, count: count, seed: seed);
  }

  /// The topic and level of every question. Topics take turns: each comes up at
  /// a medium level first, then easy, then hard.
  List<(Topic, Difficulty)> get questions {
    const levels = [Difficulty.medium, Difficulty.easy, Difficulty.hard];
    final all = allTopicsOf(grade);
    final order = [for (final i in topics.toList()..sort()) all[i]]
      ..shuffle(Random(seed));
    return [
      for (var i = 0; i < count; i++)
        (order[i % order.length], levels[i ~/ order.length % levels.length]),
    ];
  }

  /// Settles the numbers of question [turn] the same way everywhere.
  Random randomFor(int turn) => Random(seed * 100 + turn);
}
