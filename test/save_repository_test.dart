import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/data/db/app_database.dart';
import 'package:ore_forge/data/db/save_repository.dart';
import 'package:ore_forge/domain/models/player_progress.dart';

void main() {
  test('сохранение и загрузка дают тот же прогресс', () async {
    final db = openInMemoryDatabase();
    addTearDown(db.close);
    final repo = SaveRepository(db);

    final t0 = DateTime(2026, 12, 1, 12, 0, 0);
    final original = PlayerProgress.initial(now: t0, rngSeed: 9, staminaMax: 100)
        .addOre('copper', qty: 3)
        .copy(stamina: 42, xp: 150, level: 2, miningSkill: 7, pityCounter: 4);

    await repo.save(original);
    final loaded = await repo.load();

    expect(loaded, isNotNull);
    expect(loaded!.stamina, 42);
    expect(loaded.xp, 150);
    expect(loaded.level, 2);
    expect(loaded.miningSkill, 7);
    expect(loaded.pityCounter, 4);
    expect(loaded.rngSeed, 9);
    expect(loaded.oreCounts['copper'], 3);
    expect(loaded.staminaUpdatedAt, t0);
  });

  test('повторное сохранение перезаписывает, а не накапливает', () async {
    final db = openInMemoryDatabase();
    addTearDown(db.close);
    final repo = SaveRepository(db);

    final t0 = DateTime(2026, 12, 1, 12, 0, 0);
    final first = PlayerProgress.initial(now: t0, rngSeed: 1, staminaMax: 100)
        .addOre('iron', qty: 5);
    await repo.save(first);

    final second = PlayerProgress.initial(now: t0, rngSeed: 1, staminaMax: 100)
        .addOre('copper', qty: 1);
    await repo.save(second);

    final loaded = await repo.load();
    expect(loaded!.oreCounts['iron'], isNull);
    expect(loaded.oreCounts['copper'], 1);
  });
}