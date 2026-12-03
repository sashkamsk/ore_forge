import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/domain/services/bot_profile.dart';

void main() {
  test('на первом уровне броня совпадает с прежней', () {
    final bot = BotProfile.forLevel(1);
    expect(bot.defenseByZone, {'head': 3, 'torso': 4, 'arms': 2, 'legs': 2});
    expect(bot.hp, 46);
    expect(bot.attack, 8);
  });

  test('HP и атака монотонно растут с уровнем', () {
    for (var l = 1; l < 40; l++) {
      final a = BotProfile.forLevel(l);
      final b = BotProfile.forLevel(l + 1);
      expect(b.hp, greaterThan(a.hp));
      expect(b.attack, greaterThan(a.attack));
    }
  });

  test('торс защищён лучше остальных зон', () {
    final bot = BotProfile.forLevel(25);
    final torso = bot.defenseByZone['torso']!;
    for (final entry in bot.defenseByZone.entries) {
      if (entry.key == 'torso') continue;
      expect(torso, greaterThan(entry.value));
    }
  });

  test('difficulty усиливает противника', () {
    final normal = BotProfile.forLevel(10);
    final hard = BotProfile.forLevel(10, difficulty: 1.5);
    expect(hard.hp, greaterThan(normal.hp));
    expect(hard.attack, greaterThan(normal.attack));
    expect(hard.defenseByZone['torso'],
        greaterThan(normal.defenseByZone['torso']!));
  });

  test('уровень ниже единицы приравнивается к первому', () {
    expect(BotProfile.forLevel(0).hp, BotProfile.forLevel(1).hp);
    expect(BotProfile.forLevel(-5).attack, BotProfile.forLevel(1).attack);
  });
}