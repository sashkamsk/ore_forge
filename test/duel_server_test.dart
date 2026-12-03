import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/domain/models/battle.dart';
import 'package:ore_forge/domain/models/duel.dart';
import 'package:ore_forge/domain/services/duel_server.dart';

void main() {
  const defense = {'head': 2, 'torso': 4, 'arms': 2, 'legs': 2};

  DuelState start(DuelServer s, int now) => s.createDuel(
        playerAttack: 20,
        playerDefense: defense,
        seed: 42,
        nowMillis: now,
      );

  test('дуэль детерминирована при одинаковом seed', () {
    final a = DuelServer();
    final b = DuelServer();
    var sa = start(a, 1000);
    var sb = start(b, 1000);
    for (var i = 0; i < 6 && !sa.isFinished; i++) {
      sa = a.submitTurn(
          sa.id, const TurnAction(attackZone: 'torso', blockZone: 'head'), 1000 + i);
      sb = b.submitTurn(
          sb.id, const TurnAction(attackZone: 'torso', blockZone: 'head'), 1000 + i);
    }
    expect(sa, sb);
  });

  test('просроченный дедлайн применяет авто-ход', () {
    final server = DuelServer(turnSeconds: 20);
    final created = start(server, 0);
    final settled = server.getState(created.id, 25000);
    expect(settled.turn, 1);
    expect(settled.log.first, contains('Корпус'));
  });

  test('дуэль завершается и фиксирует победителя', () {
    final server = DuelServer(turnSeconds: 20);
    var state = start(server, 0);
    var t = 0;
    while (!state.isFinished && t < 200) {
      state = server.submitTurn(
        state.id,
        const TurnAction(attackZone: 'torso', blockZone: 'torso'),
        t,
      );
      t += 1;
    }
    expect(state.isFinished, isTrue);
    expect(state.playerWon, isNotNull);
  });
}