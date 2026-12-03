import '../models/forged_item.dart';
import '../models/game_content.dart';

/// Единый расчёт боевых характеристик экипировки.
/// Используется и AppBloc (бой), и CharacterState (экран персонажа).
class ItemStats {
  const ItemStats._();

  /// Медь ×1.00, железо ×1.15, серебро ×1.30,
  /// кобальт ×1.45, этерий ×1.60, валорит ×1.75.
  static double tierMultiplier(int tier) => 1.0 + 0.15 * (tier - 1);

  static ({int attack, Map<String, int> defense}) compute({
    required Iterable<ForgedItem> items,
    required GameContent content,
  }) {
    var attack = 0;
    final defense = <String, int>{};
    for (final item in items) {
      final slot = item.equippedSlot;
      if (slot == null) continue;
      final recipe = content.recipesById[item.recipeId];
      if (recipe == null) continue;
      final ore = content.oresById[item.primaryOreId];
      final qualityMult = 1.0 + item.qualityRoll / 1000.0;
      final tierMult = tierMultiplier(ore?.tier ?? 1);
      attack += (recipe.attack * qualityMult * tierMult).round();
      final def = (recipe.defense * qualityMult * tierMult).round();
      if (def > 0) defense[slot] = (defense[slot] ?? 0) + def;
    }
    return (attack: attack, defense: defense);
  }
}