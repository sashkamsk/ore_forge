import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/core/content/content_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('контент загружается из assets и проходит валидацию', () async {
    final content = await ContentLoader.load();

    expect(content.ores.length, 6);
    expect(content.caves.length, 6);
    expect(content.recipes.length, 20);
    expect(content.config.staminaMax, 100);
    expect(content.config.staminaRegenSeconds, 120);
    expect(content.ores.map((o) => o.tier).toList(), [1, 2, 3, 4, 5, 6]);

    for (final cave in content.caves) {
      expect(cave.totalWeight, greaterThan(0));
      for (final drop in cave.drops) {
        expect(
          content.oresById.containsKey(drop.oreId),
          isTrue,
          reason: '${cave.id} ссылается на несуществующую руду ${drop.oreId}',
        );
      }
    }

    for (final recipe in content.recipes) {
      expect(recipe.oreQty, greaterThan(0));
    }
  });
}