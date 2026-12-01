import 'dart:math';

import '../models/game_content.dart';

class MiningOutcome {
  const MiningOutcome({
    required this.ore,
    required this.pityTriggered,
    required this.pityCounter,
    required this.xpGained,
  });

  final Ore ore;
  final bool pityTriggered;
  final int pityCounter;
  final int xpGained;
}

class MiningEngine {
  MiningEngine({required this.content, Random? random})
      : _random = random ?? Random();

  final GameContent content;
  final Random _random;

  GameConfig get _config => content.config;

  MiningOutcome mine({
    required Cave cave,
    required int miningSkill,
    required int pityCounter,
  }) {
    final pool = _availableDrops(cave, miningSkill);
    final pityPool = pool
        .where((d) => content.oresById[d.oreId]!.tier >= _config.pityMinTier)
        .toList();
    final pityReady =
        pityCounter + 1 >= _config.pityThreshold && pityPool.isNotEmpty;
    final active = pityReady ? pityPool : pool;

    final weights = active.map((d) => _weight(d, miningSkill)).toList();
    final drop = _pick(active, weights);
    final ore = content.oresById[drop.oreId]!;

    return MiningOutcome(
      ore: ore,
      pityTriggered: pityReady,
      pityCounter: ore.tier >= _config.pityMinTier ? 0 : pityCounter + 1,
      xpGained: cave.skillXp,
    );
  }

  /// Нормированные шансы выпадения — пригодятся для подписей в UI.
  Map<String, double> chances(Cave cave, int miningSkill) {
    final pool = _availableDrops(cave, miningSkill);
    final weights = pool.map((d) => _weight(d, miningSkill)).toList();
    final total = weights.fold<double>(0, (a, b) => a + b);
    return {
      for (var i = 0; i < pool.length; i++) pool[i].oreId: weights[i] / total,
    };
  }

  List<OreDrop> _availableDrops(Cave cave, int skill) {
    final unlocked = cave.drops
        .where((d) => content.oresById[d.oreId]!.minSkill <= skill)
        .toList();
    if (unlocked.isNotEmpty) return unlocked;

    // Всё закрыто по навыку — оставляем самую бедную руду пещеры.
    final sorted = [...cave.drops]
      ..sort((a, b) => content.oresById[a.oreId]!.tier
          .compareTo(content.oresById[b.oreId]!.tier));
    return [sorted.first];
  }

  double _weight(OreDrop drop, int skill) {
    final ore = content.oresById[drop.oreId]!;
    return drop.weight * (1 + _config.skillWeightK * skill * (ore.tier - 1));
  }

  OreDrop _pick(List<OreDrop> drops, List<double> weights) {
    final total = weights.fold<double>(0, (a, b) => a + b);
    var roll = _random.nextDouble() * total;
    for (var i = 0; i < drops.length; i++) {
      roll -= weights[i];
      if (roll <= 0) return drops[i];
    }
    return drops.last;
  }
}