import 'package:drift/drift.dart';

import '../../domain/models/player_progress.dart';
import 'app_database.dart';

class SaveRepository {
  SaveRepository(this._db);

  final AppDatabase _db;

  Future<PlayerProgress?> load() async {
    final row = await _db.select(_db.playerTable).getSingleOrNull();
    if (row == null) return null;

    final stacks = await _db.select(_db.oreStackTable).get();

    return PlayerProgress(
      level: row.level,
      xp: row.xp,
      miningSkill: row.miningSkill,
      forgingSkill: row.forgingSkill,
      stamina: row.stamina,
      staminaUpdatedAt:
          DateTime.fromMillisecondsSinceEpoch(row.staminaUpdatedAtMillis),
      pityCounter: row.pityCounter,
      rngSeed: row.rngSeed,
      rngCounter: row.rngCounter,
      oreCounts: {for (final s in stacks) s.oreId: s.qty},
    );
  }

  Future<void> save(PlayerProgress p) async {
    await _db.transaction(() async {
      await _db.into(_db.playerTable).insertOnConflictUpdate(
            PlayerTableCompanion.insert(
              id: const Value(1),
              level: p.level,
              xp: p.xp,
              miningSkill: p.miningSkill,
              forgingSkill: p.forgingSkill,
              stamina: p.stamina,
              staminaUpdatedAtMillis: p.staminaUpdatedAt.millisecondsSinceEpoch,
              pityCounter: p.pityCounter,
              rngSeed: p.rngSeed,
              rngCounter: p.rngCounter,
            ),
          );

      await _db.delete(_db.oreStackTable).go();
      for (final entry in p.oreCounts.entries) {
        await _db.into(_db.oreStackTable).insertOnConflictUpdate(
              OreStackTableCompanion.insert(
                oreId: entry.key,
                qty: entry.value,
              ),
            );
      }
    });
  }
}