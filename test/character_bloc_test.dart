import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/core/content/content_loader.dart';
import 'package:ore_forge/data/db/app_database.dart';
import 'package:ore_forge/data/db/save_repository.dart';
import 'package:ore_forge/domain/models/forged_item.dart';
import 'package:ore_forge/features/character/character_bloc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('экипировка предмета обновляет состояние и БД', () async {
    final content = await ContentLoader.load();
    final db = openInMemoryDatabase();
    addTearDown(db.close);
    final repo = SaveRepository(db);

    final item = ForgedItem(
      id: 'test-item', recipeId: 'sword', primaryOreId: 'iron',
      impurityShare: 0, qualityRoll: 500, colorArgb: 0xFF000000,
      forgingSkill: 0, createdAt: DateTime.now(),
    );
    await repo.insertItem(item);

    final bloc = CharacterBloc(
      content: content, repository: repo, initialItems: [item],
    );
    addTearDown(bloc.close);

    bloc.add(const EquipItem('test-item', 'weapon'));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.equippedBySlot['weapon']?.id, 'test-item');
    final stored = await repo.loadItems();
    expect(stored.firstWhere((i) => i.id == 'test-item').equippedSlot, 'weapon');
  });
}