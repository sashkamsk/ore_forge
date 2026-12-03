import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/domain/models/forged_item.dart';
import 'package:ore_forge/domain/models/game_content.dart';
import 'package:ore_forge/domain/services/item_stats.dart';

GameContent _content() => GameContent(
      ores: const [
        Ore(
            id: 'copper',
            name: 'Медь',
            tier: 1,
            colorHex: '#B87333',
            glow: 0.0,
            hardness: 2,
            minSkill: 0,
            weightBase: 100),
        Ore(
            id: 'valorite',
            name: 'Валорит',
            tier: 6,
            colorHex: '#E23B2E',
            glow: 0.9,
            hardness: 15,
            minSkill: 75,
            weightBase: 2),
      ],
      caves: const [],
      recipes: const [
        Recipe(
            id: 'hammer',
            name: 'Молот',
            slot: 'weapon',
            kind: 'hammer',
            oreQty: 4,
            baseSuccess: 0.87,
            xpOnSuccess: 13,
            xpOnFail: 4,
            attack: 16,
            defense: 0),
        Recipe(
            id: 'plate',
            name: 'Латы',
            slot: 'torso',
            kind: 'body',
            oreQty: 5,
            baseSuccess: 0.84,
            xpOnSuccess: 16,
            xpOnFail: 5,
            attack: 0,
            defense: 16),
      ],
      config: const GameConfig(
        staminaMax: 100,
        staminaRegenSeconds: 120,
        skillWeightK: 0.015,
        pityThreshold: 20,
        pityMinTier: 3,
        forgingSkillBonus: 0.012,
        forgingTierPenalty: 0.10,
        refundOnFail: 0.40,
        minImpurityShare: 0.10,
        maxImpurityShare: 0.30,
      ),
    );

ForgedItem _item(String oreId, String recipeId, String? slot, {int quality = 0}) =>
    ForgedItem(
      id: '$recipeId-$oreId',
      recipeId: recipeId,
      primaryOreId: oreId,
      impurityShare: 0,
      qualityRoll: quality,
      colorArgb: 0xFFB87333,
      forgingSkill: 0,
      createdAt: DateTime.utc(2026, 12, 3),
      equippedSlot: slot,
    );

void main() {
  final content = _content();

  test('валоритовое оружие сильнее медного при том же качестве', () {
    final copper = ItemStats.compute(
        items: [_item('copper', 'hammer', 'weapon')], content: content);
    final valorite = ItemStats.compute(
        items: [_item('valorite', 'hammer', 'weapon')], content: content);
    expect(copper.attack, 16);
    expect(valorite.attack, 28);
    expect(valorite.attack, greaterThan(copper.attack));
  });

  test('тир повышает защиту по зоне', () {
    final copper = ItemStats.compute(
        items: [_item('copper', 'plate', 'torso')], content: content);
    final valorite = ItemStats.compute(
        items: [_item('valorite', 'plate', 'torso')], content: content);
    expect(copper.defense['torso'], 16);
    expect(valorite.defense['torso'], 28);
  });

  test('качество по-прежнему работает', () {
    final s = ItemStats.compute(
        items: [_item('copper', 'hammer', 'weapon', quality: 999)],
        content: content);
    expect(s.attack, 32);
  });

  test('неэкипированные предметы не дают характеристик', () {
    final s = ItemStats.compute(
        items: [_item('valorite', 'hammer', null)], content: content);
    expect(s.attack, 0);
    expect(s.defense, isEmpty);
  });

  test('множитель тира монотонно растёт', () {
    for (var tier = 1; tier < 6; tier++) {
      expect(ItemStats.tierMultiplier(tier + 1),
          greaterThan(ItemStats.tierMultiplier(tier)));
    }
    expect(ItemStats.tierMultiplier(1), 1.0);
    expect(ItemStats.tierMultiplier(6), closeTo(1.75, 1e-9));
  });
}