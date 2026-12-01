import 'dart:math' as math;

import '../services/mining_engine.dart';
import 'game_content.dart';

class PlayerProgress {
  const PlayerProgress({
    required this.level,
    required this.xp,
    required this.miningSkill,
    required this.forgingSkill,
    required this.stamina,
    required this.staminaUpdatedAt,
    required this.pityCounter,
    required this.rngSeed,
    required this.rngCounter,
    required this.oreCounts,
  });

  factory PlayerProgress.initial({
    required DateTime now,
    required int rngSeed,
    required int staminaMax,
  }) =>
      PlayerProgress(
        level: 1,
        xp: 0,
        miningSkill: 0,
        forgingSkill: 0,
        stamina: staminaMax,
        staminaUpdatedAt: now,
        pityCounter: 0,
        rngSeed: rngSeed,
        rngCounter: 0,
        oreCounts: const {},
      );

  final int level;
  final int xp;
  final int miningSkill;
  final int forgingSkill;
  final int stamina;
  final DateTime staminaUpdatedAt;
  final int pityCounter;
  final int rngSeed;
  final int rngCounter;
  final Map<String, int> oreCounts;

  static int levelForXp(int xp) => 1 + xp ~/ 100;

  bool canAfford(int cost) => stamina >= cost;

  /// Начисляет выносливость за целые прошедшие интервалы.
  /// Незакрытый остаток времени не сгорает, а переносится вперёд.
  PlayerProgress regenerateStamina(
    DateTime now, {
    required int max,
    required int regenSeconds,
  }) {
    if (stamina >= max) return this;
    final elapsed = now.difference(staminaUpdatedAt).inSeconds;
    final gained = elapsed ~/ regenSeconds;
    if (gained <= 0) return this;

    return copy(
      stamina: math.min(max, stamina + gained),
      staminaUpdatedAt:
          staminaUpdatedAt.add(Duration(seconds: gained * regenSeconds)),
    );
  }

  PlayerProgress addOre(String oreId, {int qty = 1}) => copy(
        oreCounts: {...oreCounts, oreId: (oreCounts[oreId] ?? 0) + qty},
      );

  PlayerProgress addXp(int amount) {
    final newXp = xp + amount;
    return copy(xp: newXp, level: levelForXp(newXp));
  }

  PlayerProgress afterMine({
    required MiningOutcome outcome,
    required Cave cave,
  }) {
    var next = copy(stamina: stamina - cave.staminaCost);
    next = next.addOre(outcome.ore.id);
    next = next.addXp(outcome.xpGained);
    return next.copy(
      miningSkill: math.min(100, next.miningSkill + 1),
      pityCounter: outcome.pityCounter,
      rngCounter: rngCounter + 1,
    );
  }

  PlayerProgress copy({
    int? level,
    int? xp,
    int? miningSkill,
    int? forgingSkill,
    int? stamina,
    DateTime? staminaUpdatedAt,
    int? pityCounter,
    int? rngSeed,
    int? rngCounter,
    Map<String, int>? oreCounts,
  }) =>
      PlayerProgress(
        level: level ?? this.level,
        xp: xp ?? this.xp,
        miningSkill: miningSkill ?? this.miningSkill,
        forgingSkill: forgingSkill ?? this.forgingSkill,
        stamina: stamina ?? this.stamina,
        staminaUpdatedAt: staminaUpdatedAt ?? this.staminaUpdatedAt,
        pityCounter: pityCounter ?? this.pityCounter,
        rngSeed: rngSeed ?? this.rngSeed,
        rngCounter: rngCounter ?? this.rngCounter,
        oreCounts: oreCounts ?? this.oreCounts,
      );
}