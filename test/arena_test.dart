import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/domain/models/game_content.dart';
import 'package:ore_forge/domain/services/bot_profile.dart';

void main() {
  test('Arena.fromJson читает все поля', () {
    final arena = Arena.fromJson({
      'id': 'arena_veteran',
      'name': 'Круг ветеранов',
      'unlockLevel': 10,
      'difficulty': 1.35,
      'xpWin': 80,
      'xpLose': 14,
    });
    expect(arena.id, 'arena_veteran');
    expect(arena.unlockLevel, 10);
    expect(arena.difficulty, closeTo(1.35, 1e-9));
    expect(arena.xpWin, 80);
    expect(arena.xpLose, 14);
  });

  test('без arenas.json используется базовая арена', () {
    final content = GameContent(
      ores: const [
        Ore(id: 'copper', name: 'Медь', tier: 1, colorHex: '#B87333',
            glow: 0.0, hardness: 2, minSkill: 0, weightBase: 100),
      ],
      caves: const [],
      recipes: const [],
      config: const GameConfig(
        staminaMax: 100, staminaRegenSeconds: 120, skillWeightK: 0.015,
        pityThreshold: 20, pityMinTier: 3, forgingSkillBonus: 0.012,
        forgingTierPenalty: 0.10, refundOnFail: 0.40,
        minImpurityShare: 0.10, maxImpurityShare: 0.30,
      ),
    );
    expect(content.arenas, isEmpty);
    expect(content.effectiveArenas.single.id, Arena.fallback.id);
    expect(Arena.fallback.xpWin, 50);
    expect(Arena.fallback.xpLose, 10);
  });

  test('арены индексируются по id', () {
    final content = GameContent(
      ores: const [
        Ore(id: 'copper', name: 'Медь', tier: 1, colorHex: '#B87333',
            glow: 0.0, hardness: 2, minSkill: 0, weightBase: 100),
      ],
      caves: const [],
      recipes: const [],
      arenas: const [Arena.fallback],
      config: const GameConfig(
        staminaMax: 100, staminaRegenSeconds: 120, skillWeightK: 0.015,
        pityThreshold: 20, pityMinTier: 3, forgingSkillBonus: 0.012,
        forgingTierPenalty: 0.10, refundOnFail: 0.40,
        minImpurityShare: 0.10, maxImpurityShare: 0.30,
      ),
    );
    expect(content.arenasById['arena_common'], isNotNull);
  });

  test('сложность арены усиливает бота', () {
    final easy = BotProfile.forLevel(20, difficulty: 0.75);
    final normal = BotProfile.forLevel(20);
    final champion = BotProfile.forLevel(20, difficulty: 1.75);
    expect(easy.hp, lessThan(normal.hp));
    expect(champion.hp, greaterThan(normal.hp));
    expect(champion.attack, greaterThan(normal.attack));
  });
}