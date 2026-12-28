import 'dart:math';

import 'battle.dart';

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

/// Everything that is kept when the game closes. Holds no personal data.
class Progress {
  const Progress({
    this.gold = 0,
    this.army = BattleRules.startingArmy,
    this.castles = const {},
    this.storySeen = false,
    this.muted = false,
  });

  /// Missing or odd values fall back to those of a new game.
  factory Progress.fromJson(Map<String, Object?> json) {
    final castles = json['castles'];
    return Progress(
      gold: _count(json['gold']),
      army: max(BattleRules.startingArmy, _count(json['army'])),
      castles: {
        if (castles is Map<String, Object?>)
          for (final MapEntry(:key, :value) in castles.entries)
            if (value is Map<String, Object?>)
              key: CastleProgress.fromJson(value),
      },
      storySeen: json['storySeen'] == true,
      muted: json['muted'] == true,
    );
  }

  final int gold;
  final int army;

  /// By castle id.
  final Map<String, CastleProgress> castles;
  final bool storySeen;
  final bool muted;

  CastleProgress castle(String id) => castles[id] ?? const CastleProgress();

  Progress copyWith({
    int? gold,
    int? army,
    Map<String, CastleProgress>? castles,
    bool? storySeen,
    bool? muted,
  }) => Progress(
    gold: gold ?? this.gold,
    army: army ?? this.army,
    castles: castles ?? this.castles,
    storySeen: storySeen ?? this.storySeen,
    muted: muted ?? this.muted,
  );

  /// Takes over the state of a battle, which may still be going on.
  Progress withBattle(Battle battle) => copyWith(
    gold: battle.gold,
    army: battle.army,
    castles: {
      ...castles,
      battle.castle.id: CastleProgress(
        securedRegions: battle.securedRegions,
        bestStars: max(castle(battle.castle.id).bestStars, battle.stars),
      ),
    },
  );

  /// A new game. Settings stay as they are.
  Progress restarted() => Progress(muted: muted);

  Map<String, Object?> toJson() => {
    'version': 1,
    'gold': gold,
    'army': army,
    'castles': {
      for (final MapEntry(:key, :value) in castles.entries) key: value.toJson(),
    },
    'storySeen': storySeen,
    'muted': muted,
  };
}

int _count(Object? value) => value is int && value > 0 ? value : 0;
