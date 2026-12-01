class Ore {
  const Ore({
    required this.id,
    required this.name,
    required this.tier,
    required this.colorHex,
    required this.glow,
    required this.hardness,
    required this.minSkill,
    required this.weightBase,
  });

  final String id;
  final String name;
  final int tier;
  final String colorHex;
  final double glow;
  final int hardness;
  final int minSkill;
  final int weightBase;

  factory Ore.fromJson(Map<String, dynamic> json) => Ore(
        id: json['id'] as String,
        name: json['name'] as String,
        tier: (json['tier'] as num).toInt(),
        colorHex: json['color'] as String,
        glow: (json['glow'] as num).toDouble(),
        hardness: (json['hardness'] as num).toInt(),
        minSkill: (json['minSkill'] as num).toInt(),
        weightBase: (json['weightBase'] as num).toInt(),
      );
}

class OreDrop {
  const OreDrop({required this.oreId, required this.weight});

  final String oreId;
  final int weight;

  factory OreDrop.fromJson(Map<String, dynamic> json) => OreDrop(
        oreId: json['ore'] as String,
        weight: (json['weight'] as num).toInt(),
      );
}

class Cave {
  const Cave({
    required this.id,
    required this.name,
    required this.unlockLevel,
    required this.staminaCost,
    required this.skillXp,
    required this.drops,
  });

  final String id;
  final String name;
  final int unlockLevel;
  final int staminaCost;
  final int skillXp;
  final List<OreDrop> drops;

  int get totalWeight => drops.fold(0, (sum, d) => sum + d.weight);

  factory Cave.fromJson(Map<String, dynamic> json) => Cave(
        id: json['id'] as String,
        name: json['name'] as String,
        unlockLevel: (json['unlockLevel'] as num).toInt(),
        staminaCost: (json['staminaCost'] as num).toInt(),
        skillXp: (json['skillXp'] as num).toInt(),
        drops: (json['drops'] as List)
            .map((e) => OreDrop.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class GameConfig {
  const GameConfig({
    required this.staminaMax,
    required this.staminaRegenSeconds,
    required this.skillWeightK,
    required this.pityThreshold,
    required this.pityMinTier,
    required this.forgingSkillBonus,
    required this.forgingTierPenalty,
    required this.refundOnFail,
    required this.minImpurityShare,
    required this.maxImpurityShare,
  });

  final int staminaMax;
  final int staminaRegenSeconds;
  final double skillWeightK;
  final int pityThreshold;
  final int pityMinTier;
  final double forgingSkillBonus;
  final double forgingTierPenalty;
  final double refundOnFail;
  final double minImpurityShare;
  final double maxImpurityShare;

  factory GameConfig.fromJson(Map<String, dynamic> json) {
    final stamina = json['stamina'] as Map<String, dynamic>;
    final mining = json['mining'] as Map<String, dynamic>;
    final forging = json['forging'] as Map<String, dynamic>;
    final alloy = json['alloy'] as Map<String, dynamic>;

    return GameConfig(
      staminaMax: (stamina['max'] as num).toInt(),
      staminaRegenSeconds: (stamina['regenSeconds'] as num).toInt(),
      skillWeightK: (mining['skillWeightK'] as num).toDouble(),
      pityThreshold: (mining['pityThreshold'] as num).toInt(),
      pityMinTier: (mining['pityMinTier'] as num).toInt(),
      forgingSkillBonus: (forging['skillBonus'] as num).toDouble(),
      forgingTierPenalty: (forging['tierPenalty'] as num).toDouble(),
      refundOnFail: (forging['refundOnFail'] as num).toDouble(),
      minImpurityShare: (alloy['minImpurityShare'] as num).toDouble(),
      maxImpurityShare: (alloy['maxImpurityShare'] as num).toDouble(),
    );
  }
}

class GameContent {
  GameContent({
    required this.ores,
    required this.caves,
    required this.config,
  }) : oresById = {for (final ore in ores) ore.id: ore};

  final List<Ore> ores;
  final List<Cave> caves;
  final GameConfig config;
  final Map<String, Ore> oresById;
}