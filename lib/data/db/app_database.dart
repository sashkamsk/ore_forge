import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DataClassName('PlayerRow')
class PlayerTable extends Table {
  IntColumn get id => integer()();
  IntColumn get level => integer()();
  IntColumn get xp => integer()();
  IntColumn get miningSkill => integer()();
  IntColumn get forgingSkill => integer()();
  IntColumn get stamina => integer()();
  IntColumn get staminaUpdatedAtMillis => integer()();
  IntColumn get pityCounter => integer()();
  IntColumn get rngSeed => integer()();
  IntColumn get rngCounter => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OreStackRow')
class OreStackTable extends Table {
  TextColumn get oreId => text()();
  IntColumn get qty => integer()();

  @override
  Set<Column> get primaryKey => {oreId};
}

@DataClassName('ItemRow')
class ItemsTable extends Table {
  TextColumn get id => text()();
  TextColumn get recipeId => text()();
  TextColumn get primaryOreId => text()();
  TextColumn get impurityOreId => text().nullable()();
  RealColumn get impurityShare => real()();
  IntColumn get qualityRoll => integer()();
  IntColumn get colorArgb => integer()();
  IntColumn get forgingSkill => integer()();
  IntColumn get createdAtMillis => integer()();
  TextColumn get equippedSlot => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [PlayerTable, OreStackTable, ItemsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(itemsTable);
          }
        },
      );
}

Future<AppDatabase> openDatabase() async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File(p.join(dir.path, 'ore_forge.sqlite'));
  return AppDatabase(NativeDatabase.createInBackground(file));
}

AppDatabase openInMemoryDatabase() => AppDatabase(NativeDatabase.memory());