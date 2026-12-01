import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/core/content/content_loader.dart';
import 'package:ore_forge/domain/models/game_content.dart';
import 'package:ore_forge/domain/services/mining_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameContent content;

  setUpAll(() async {
    content = await ContentLoader.load();
  });

  test('одинаковый seed даёт одинаковую последовательность', () {
    final cave = content.caves.first;
    final a = MiningEngine(content: content, random: Random(42));
    final b = MiningEngine(content: content, random: Random(42));

    for (var i = 0; i < 50; i++) {
      expect(
        a.mine(cave: cave, miningSkill: 30, pityCounter: 0).ore.id,
        b.mine(cave: cave, miningSkill: 30, pityCounter: 0).ore.id,
      );
    }
  });

  test('навык повышает долю высоких тиров', () {
    final cave = content.caves.firstWhere((c) => c.id == 'cave_03');

    double share(int skill) {
      final engine = MiningEngine(content: content, random: Random(7));
      const n = 10000;
      var high = 0;
      for (var i = 0; i < n; i++) {
        final ore =
            engine.mine(cave: cave, miningSkill: skill, pityCounter: 0).ore;
        if (ore.tier >= 3) high++;
      }
      return high / n;
    }

    expect(share(80), greaterThan(share(20) + 0.10));
  });

  test('pity гарантирует тир 3+ на 25-й попытке', () {
    final cave = content.caves.firstWhere((c) => c.id == 'cave_03');
    final engine = MiningEngine(content: content, random: Random(1));

    final outcome =
        engine.mine(cave: cave, miningSkill: 80, pityCounter: 24);

    expect(outcome.pityTriggered, isTrue);
    expect(outcome.ore.tier, greaterThanOrEqualTo(3));
    expect(outcome.pityCounter, 0);
  });

  test('в пещере без высоких тиров pity не срабатывает', () {
    final cave = content.caves.first;
    final engine = MiningEngine(content: content, random: Random(1));

    final outcome =
        engine.mine(cave: cave, miningSkill: 0, pityCounter: 24);

    expect(outcome.pityTriggered, isFalse);
    expect(outcome.pityCounter, 25);
  });

  test('закрытые по навыку руды не выпадают', () {
    final cave = content.caves.firstWhere((c) => c.id == 'cave_04');
    final engine = MiningEngine(content: content, random: Random(3));

    for (var i = 0; i < 200; i++) {
      final ore =
          engine.mine(cave: cave, miningSkill: 0, pityCounter: 0).ore;
      expect(ore.id, 'silver');
    }
  });

  test('шансы нормированы в единицу', () {
    final engine = MiningEngine(content: content);
    final cave = content.caves.firstWhere((c) => c.id == 'cave_03');

    final sum =
        engine.chances(cave, 80).values.fold<double>(0, (a, b) => a + b);

    expect(sum, closeTo(1.0, 1e-9));
  });
}