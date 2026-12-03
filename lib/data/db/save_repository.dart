import 'package:drift/drift.dart';

import '../../domain/models/forged_item.dart';
import '../../domain/models/player_progress.dart';
import 'app_database.dart';

class SaveRepository {
  SaveRepository(this._db);

  final AppDatabase _db;

  Future<PlayerProgress?> load() async {
    final row = await _db.select(_db.playerTable).getSingleOrNull();
    if (row == null) return null;

    final oreRows = await _db.select(_db.oreStackTable).get();
    final oreCounts = {for (final r in oreRows) r.oreId: r.qty};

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
      oreCounts: oreCounts,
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

  Future<List<ForgedItem>> loadItems() async {
    final rows = await _db.select(_db.itemsTable).get();
    return rows
        .map((r) => ForgedItem(
              id: r.id,
              recipeId: r.recipeId,
              primaryOreId: r.primaryOreId,
              impurityOreId: r.impurityOreId,
              impurityShare: r.impurityShare,
              qualityRoll: r.qualityRoll,
              colorArgb: r.colorArgb,
              forgingSkill: r.forgingSkill,
              createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAtMillis),
              equippedSlot: r.equippedSlot,
            ))
        .toList();
  }

  Future<void> insertItem(ForgedItem item) async {
    await _db.into(_db.itemsTable).insertOnConflictUpdate(
          ItemsTableCompanion.insert(
            id: item.id,
            recipeId: item.recipeId,
            primaryOreId: item.primaryOreId,
            impurityOreId: Value(item.impurityOreId),
            impurityShare: item.impurityShare,
            qualityRoll: item.qualityRoll,
            colorArgb: item.colorArgb,
            forgingSkill: item.forgingSkill,
            createdAtMillis: item.createdAt.millisecondsSinceEpoch,
            equippedSlot: Value(item.equippedSlot),
          ),
        );
  }
    Future<void> equipItem(String itemId, String slot) async {
    await _db.transaction(() async {
      // Снять текущий предмет из этого слота
      await (_db.update(_db.itemsTable)
            ..where((t) => t.equippedSlot.equals(slot)))
          .write(const ItemsTableCompanion(equippedSlot: Value(null)));
      // Снять этот предмет из любого другого слота (на всякий случай)
      await (_db.update(_db.itemsTable)
            ..where((t) => t.id.equals(itemId)))
          .write(const ItemsTableCompanion(equippedSlot: Value(null)));
      // Экипировать
      await (_db.update(_db.itemsTable)
            ..where((t) => t.id.equals(itemId)))
          .write(ItemsTableCompanion(equippedSlot: Value(slot)));
    });
  }

  Future<void> unequipItem(String slot) async {
    await (_db.update(_db.itemsTable)
          ..where((t) => t.equippedSlot.equals(slot)))
        .write(const ItemsTableCompanion(equippedSlot: Value(null)));
  }
}