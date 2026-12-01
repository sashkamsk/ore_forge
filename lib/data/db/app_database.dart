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

@DriftDatabase(tables: [PlayerTable, OreStackTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;
}

Future<AppDatabase> openDatabase() async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File(p.join(dir.path, 'ore_forge.sqlite'));
  return AppDatabase(NativeDatabase.createInBackground(file));
}

AppDatabase openInMemoryDatabase() => AppDatabase(NativeDatabase.memory());