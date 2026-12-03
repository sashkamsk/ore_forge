import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/core/content/content_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('контент загружается из assets и проходит валидацию', () async {
    final content = await ContentLoader.load();

    expect(content.ores, isNotEmpty);
    expect(content.caves, isNotEmpty);
    expect(content.recipes, isNotEmpty);

    // Идентификаторы уникальны.
    expect(content.oresById.length, content.ores.length);
    expect(content.recipesById.length, content.recipes.length);
    expect(content.arenasById.length, content.arenas.length);

    // Базовые id на месте — на них ссылаются существующие сохранения.
    for (final id in [
      'copper', 'iron', 'silver', 'cobalt', 'etherium', 'valorite'
    ]) {
      expect(content.oresById.containsKey(id), isTrue, reason: 'нет руды $id');
    }
    for (final id in ['sword', 'hammer', 'helmet', 'body', 'boots', 'shield']) {
      expect(content.recipesById.containsKey(id), isTrue,
          reason: 'нет рецепта $id');
    }

    // Пещеры упорядочены по уровню открытия.
    final levels = content.caves.map((c) => c.unlockLevel).toList();
    final sorted = [...levels]..sort();
    expect(levels, sorted);

    // Жилы ссылаются на существующие руды, веса положительные.
    for (final cave in content.caves) {
      expect(cave.totalWeight, greaterThan(0));
      for (final drop in cave.drops) {
        expect(content.oresById.containsKey(drop.oreId), isTrue,
            reason: 'пещера ${cave.id}: неизвестная руда ${drop.oreId}');
        expect(drop.weight, greaterThan(0));
      }
    }

    // Рецепты: допустимые слоты, положительная стоимость, шанс в пределах.
    const slots = {'weapon', 'head', 'torso', 'arms', 'legs'};
    for (final recipe in content.recipes) {
      expect(slots.contains(recipe.slot), isTrue,
          reason: 'рецепт ${recipe.id}: слот ${recipe.slot}');
      expect(recipe.oreQty, greaterThan(0));
      expect(recipe.baseSuccess, inInclusiveRange(0.0, 1.0));
    }

    // Конфиг в разумных пределах.
    expect(content.config.staminaMax, greaterThan(0));
    expect(content.config.staminaRegenSeconds, greaterThan(0));

    // Арены: если файл загружен, параметры корректны.
    for (final arena in content.arenas) {
      expect(arena.difficulty, greaterThan(0));
      expect(arena.unlockLevel, greaterThanOrEqualTo(1));
      expect(arena.xpWin, greaterThanOrEqualTo(0));
      expect(arena.xpLose, greaterThanOrEqualTo(0));
    }
    expect(content.effectiveArenas, isNotEmpty);
  });
}