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

  /// Цвет как ARGB-int — для тинта спрайтов и смешивания сплавов.
  int get color =>
      0xFF000000 | int.parse(colorHex.replaceFirst('#', ''), radix: 16);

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

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.slot,
    required this.kind,
    required this.oreQty,
    required this.baseSuccess,
    required this.xpOnSuccess,
    required this.xpOnFail,
    required this.attack,
    required this.defense,
  });

  final String id;
  final String name;
  final String slot;
  final String kind;
  final int oreQty;
  final double baseSuccess;
  final int xpOnSuccess;
  final int xpOnFail;
  final int attack;
  final int defense;

  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
        id: json['id'] as String,
        name: json['name'] as String,
        slot: json['slot'] as String,
        kind: json['kind'] as String,
        oreQty: (json['oreQty'] as num).toInt(),
        baseSuccess: (json['baseSuccess'] as num).toDouble(),
        xpOnSuccess: (json['xpOnSuccess'] as num).toInt(),
        xpOnFail: (json['xpOnFail'] as num).toInt(),
        attack: (json['attack'] as num).toInt(),
        defense: (json['defense'] as num).toInt(),
      );
}

/// Уровень арены: множитель силы противника и награда опытом.
class Arena {
  const Arena({
    required this.id,
    required this.name,
    required this.unlockLevel,
    required this.difficulty,
    required this.xpWin,
    required this.xpLose,
  });

  final String id;
  final String name;
  final int unlockLevel;
  final double difficulty;
  final int xpWin;
  final int xpLose;

  /// Используется, если arenas.json отсутствует или пуст.
  static const fallback = Arena(
    id: 'arena_common',
    name: 'Общий круг',
    unlockLevel: 1,
    difficulty: 1.0,
    xpWin: 50,
    xpLose: 10,
  );

  factory Arena.fromJson(Map<String, dynamic> json) => Arena(
        id: json['id'] as String,
        name: json['name'] as String,
        unlockLevel: (json['unlockLevel'] as num).toInt(),
        difficulty: (json['difficulty'] as num).toDouble(),
        xpWin: (json['xpWin'] as num).toInt(),
        xpLose: (json['xpLose'] as num).toInt(),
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
    required this.recipes,
    required this.config,
    this.arenas = const [],
  })  : oresById = {for (final ore in ores) ore.id: ore},
        recipesById = {for (final recipe in recipes) recipe.id: recipe},
        arenasById = {for (final arena in arenas) arena.id: arena};

  final List<Ore> ores;
  final List<Cave> caves;
  final List<Recipe> recipes;
  final GameConfig config;
  final List<Arena> arenas;
  final Map<String, Ore> oresById;
  final Map<String, Recipe> recipesById;
  final Map<String, Arena> arenasById;

  /// Арены для UI: если контент не загрузился, показываем базовую.
  List<Arena> get effectiveArenas =>
      arenas.isEmpty ? const [Arena.fallback] : arenas;
}