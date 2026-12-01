import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/domain/models/game_content.dart';
import 'package:ore_forge/domain/models/player_progress.dart';
import 'package:ore_forge/domain/services/mining_engine.dart';

void main() {
  final t0 = DateTime(2026, 12, 1, 12, 0, 0);

  PlayerProgress fresh() =>
      PlayerProgress.initial(now: t0, rngSeed: 7, staminaMax: 100);

  test('регенерация начисляет по целым интервалам', () {
    final p = fresh().copy(stamina: 0);
    final after = p.regenerateStamina(
      t0.add(const Duration(seconds: 300)),
      max: 100,
      regenSeconds: 180,
    );
    expect(after.stamina, 1);
  });

  test('регенерация не превышает максимум', () {
    final p = fresh().copy(stamina: 99);
    final after = p.regenerateStamina(
      t0.add(const Duration(hours: 5)),
      max: 100,
      regenSeconds: 180,
    );
    expect(after.stamina, 100);
  });

  test('остаток времени не сгорает', () {
    final p = fresh().copy(stamina: 0);
    final first = p.regenerateStamina(
      t0.add(const Duration(seconds: 300)),
      max: 100,
      regenSeconds: 180,
    );
    final second = first.regenerateStamina(
      t0.add(const Duration(seconds: 360)),
      max: 100,
      regenSeconds: 180,
    );
    expect(second.stamina, 2);
  });

  test('нельзя копать без выносливости', () {
    expect(fresh().copy(stamina: 4).canAfford(5), isFalse);
    expect(fresh().copy(stamina: 5).canAfford(5), isTrue);
  });

  test('addOre накапливает счётчики', () {
    final p = fresh().addOre('copper').addOre('copper').addOre('iron');
    expect(p.oreCounts['copper'], 2);
    expect(p.oreCounts['iron'], 1);
  });

  test('уровень растёт каждые 100 опыта', () {
    expect(PlayerProgress.levelForXp(99), 1);
    expect(PlayerProgress.levelForXp(100), 2);
    expect(PlayerProgress.levelForXp(250), 3);
  });

  test('afterMine списывает выносливость и начисляет руду, опыт, pity', () {
    const ore = Ore(
      id: 'copper',
      name: 'Медь',
      tier: 1,
      colorHex: '#B87333',
      glow: 0,
      hardness: 2,
      minSkill: 0,
      weightBase: 100,
    );
    const cave = Cave(
      id: 'c',
      name: 'Тестовая',
      unlockLevel: 1,
      staminaCost: 5,
      skillXp: 3,
      drops: [],
    );
    const outcome = MiningOutcome(
      ore: ore,
      pityTriggered: false,
      pityCounter: 1,
      xpGained: 3,
    );

    final p = fresh().afterMine(outcome: outcome, cave: cave);

    expect(p.stamina, 95);
    expect(p.oreCounts['copper'], 1);
    expect(p.xp, 3);
    expect(p.pityCounter, 1);
    expect(p.rngCounter, 1);
    expect(p.miningSkill, 1);
  });
}