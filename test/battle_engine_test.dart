import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/domain/models/battle.dart';
import 'package:ore_forge/domain/services/battle_engine.dart';

void main() {
  test('митигация нелинейна', () {
    final engine = BattleEngine();
    expect(engine.mitig(0), 0.0);
    expect(engine.mitig(10), closeTo(0.5, 0.01));
    expect(engine.mitig(100), closeTo(0.91, 0.01));
  });

  test('блок снижает урон', () {
    final engine = BattleEngine();
    final dmgBlocked = engine.calcDamage(attack: 10, defense: 0, blocked: true);
    final dmgUnblocked = engine.calcDamage(attack: 10, defense: 0, blocked: false);
    expect(dmgBlocked, lessThan(dmgUnblocked));
  });

  test('детерминизм при одинаковом seed', () {
    final a = BattleEngine(random: Random(42));
    final b = BattleEngine(random: Random(42));
    const state = BattleState(
      playerHp: 50,
      botHp: 50,
      playerMaxHp: 50,
      botMaxHp: 50,
      turn: 0,
      log: [],
      playerDefenseByZone: {'head': 2, 'torso': 4, 'arms': 2, 'legs': 2},
      botDefenseByZone: {'head': 2, 'torso': 4, 'arms': 2, 'legs': 2},
      playerAttack: 10,
      botAttack: 10,
    );
    const action = TurnAction(attackZone: 'head', blockZone: 'torso');
    expect(a.resolveTurn(state, action), b.resolveTurn(state, action));
  });
}