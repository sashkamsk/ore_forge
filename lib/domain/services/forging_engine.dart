import 'dart:math';

import '../models/game_content.dart';

class ForgingOutcome {
  const ForgingOutcome({
    required this.success,
    required this.itemColor,
    required this.qualityRoll,
    required this.refundOreQty,
    required this.xpGained,
  });

  final bool success;
  final int itemColor;
  final int qualityRoll;
  final int refundOreQty;
  final int xpGained;
}

/// Линейно подмешивает цвет примеси к цвету основной руды.
int mixOreColors(int primary, int impurity, double share) {
  final t = share.clamp(0.0, 1.0);
  int channel(int p, int i) => (p + (i - p) * t).round();
  final r = channel((primary >> 16) & 0xFF, (impurity >> 16) & 0xFF);
  final g = channel((primary >> 8) & 0xFF, (impurity >> 8) & 0xFF);
  final b = channel(primary & 0xFF, impurity & 0xFF);
  return 0xFF000000 | (r << 16) | (g << 8) | b;
}

class ForgingEngine {
  ForgingEngine({required this.content, Random? random})
      : _random = random ?? Random();

  final GameContent content;
  final Random _random;

  double successChance({
    required Recipe recipe,
    required Ore primary,
    required int forgingSkill,
  }) {
    final cfg = content.config;
    final raw = recipe.baseSuccess +
        cfg.forgingSkillBonus * forgingSkill -
        cfg.forgingTierPenalty * (primary.tier - 1);
    return raw.clamp(0.05, 0.99).toDouble();
  }

  ForgingOutcome forge({
    required Recipe recipe,
    required Ore primary,
    Ore? impurity,
    double impurityShare = 0,
    required int forgingSkill,
  }) {
    final cfg = content.config;
    final share = impurity == null
        ? 0.0
        : impurityShare
            .clamp(cfg.minImpurityShare, cfg.maxImpurityShare)
            .toDouble();

    final chance = successChance(
      recipe: recipe,
      primary: primary,
      forgingSkill: forgingSkill,
    );
    final success = _random.nextDouble() < chance;
    final color = impurity == null
        ? primary.color
        : mixOreColors(primary.color, impurity.color, share);

    return ForgingOutcome(
      success: success,
      itemColor: color,
      qualityRoll: _random.nextInt(1000),
      refundOreQty: success ? 0 : (recipe.oreQty * cfg.refundOnFail).floor(),
      xpGained: success ? recipe.xpOnSuccess : recipe.xpOnFail,
    );
  }
}