import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/domain/models/battle.dart';
import 'package:ore_forge/domain/services/bot_profile.dart';
import 'package:ore_forge/domain/services/duel_server.dart';

void main() {
  DuelState create(DuelServer server, int level, {double difficulty = 1.0}) =>
      server.createDuel(
        playerAttack: 20,
        playerDefense: const {'head': 5, 'torso': 10, 'arms': 4, 'legs': 4},
        seed: 20261201,
        nowMillis: 0,
        level: level,
        difficulty: difficulty,
      );

  test('соперник в дуэли использует тот же профиль, что и бот на арене', () {
    final server = DuelServer();
    final duel = create(server, 25);
    final bot = BotProfile.forLevel(25);
    expect(duel.oppAttack, bot.attack);
    expect(duel.oppDefense, bot.defenseByZone);
  });

  test('HP остаются симметричными', () {
    final duel = create(DuelServer(), 10);
    expect(duel.playerHp, 150);
    expect(duel.oppHp, 150);
    expect(duel.maxHp, 150);
  });

  test('сила соперника растёт с уровнем', () {
    final server = DuelServer();
    final low = create(server, 1);
    final high = create(server, 25);
    expect(high.oppAttack, greaterThan(low.oppAttack));
    expect(high.oppDefense['torso'], greaterThan(low.oppDefense['torso']!));
  });

  test('difficulty усиливает соперника', () {
    final server = DuelServer();
    final normal = create(server, 20);
    final hard = create(server, 20, difficulty: 1.75);
    expect(hard.oppAttack, greaterThan(normal.oppAttack));
  });

  test('одинаковый seed даёт одинаковый исход хода', () {
    final a = create(DuelServer(), 15);
    final b = create(DuelServer(), 15);
    final sa = DuelServer();
    final sb = DuelServer();
    final da = create(sa, 15);
    final db = create(sb, 15);
    const action = TurnAction(attackZone: 'head', blockZone: 'torso');
    final ra = sa.submitTurn(da.id, action, 1000);
    final rb = sb.submitTurn(db.id, action, 1000);
    expect(ra.playerHp, rb.playerHp);
    expect(ra.oppHp, rb.oppHp);
    expect(a.oppAttack, b.oppAttack);
  });
}