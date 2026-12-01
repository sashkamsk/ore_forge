import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/core/content/content_loader.dart';
import 'package:ore_forge/data/db/app_database.dart';
import 'package:ore_forge/data/db/save_repository.dart';
import 'package:ore_forge/domain/models/player_progress.dart';
import 'package:ore_forge/features/forge/forge_bloc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final t0 = DateTime(2026, 12, 1, 12, 0, 0);

  test('ковка тратит руду, начисляет опыт и сохраняет изделие', () async {
    final content = await ContentLoader.load();
    final db = openInMemoryDatabase();
    addTearDown(db.close);
    final repo = SaveRepository(db);

    final start = PlayerProgress.initial(now: t0, rngSeed: 3, staminaMax: 100)
        .addOre('copper', qty: 5);

    final bloc = ForgeBloc(
      content: content,
      repository: repo,
      initialProgress: start,
      rngSeed: 8,
    );
    addTearDown(bloc.close);

    bloc.add(const RecipeSelected('fork'));
    bloc.add(const PrimaryOreSelected('copper'));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    bloc.add(const ForgePressed());
    await Future<void>.delayed(const Duration(milliseconds: 80));

    final s = bloc.state;
    expect(s.progress.oreCounts['copper'], 3);
    expect(s.progress.xp, greaterThan(0));
    expect(s.lastOutcome, isNotNull);
    expect(s.items.length, s.lastOutcome!.success ? 1 : 0);

    final stored = await repo.loadItems();
    expect(stored.length, s.items.length);
  });

  test('не хватает руды — состояние не меняется', () async {
    final content = await ContentLoader.load();
    final db = openInMemoryDatabase();
    addTearDown(db.close);
    final repo = SaveRepository(db);

    final start = PlayerProgress.initial(now: t0, rngSeed: 3, staminaMax: 100)
        .addOre('copper', qty: 1);

    final bloc = ForgeBloc(
      content: content,
      repository: repo,
      initialProgress: start,
      rngSeed: 8,
    );
    addTearDown(bloc.close);

    bloc.add(const RecipeSelected('body'));
    bloc.add(const PrimaryOreSelected('copper'));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    bloc.add(const ForgePressed());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.progress.oreCounts['copper'], 1);
    expect(bloc.state.lastOutcome, isNull);
  });
}