import 'dart:math';

import '../models/battle.dart';
import '../models/duel.dart';
import 'battle_engine.dart';
import 'bot_profile.dart';

class DuelServer {
  DuelServer({this.turnSeconds = 20});

  final int turnSeconds;
  final Map<String, _DuelRecord> _duels = {};
  int _seq = 0;

  static const defaultAction = TurnAction(attackZone: 'torso', blockZone: 'torso');

  DuelState createDuel({
    required int playerAttack,
    required Map<String, int> playerDefense,
    required int seed,
    required int nowMillis,
    int level = 1,
    double difficulty = 1.0,
  }) {
    final id = 'duel-${++_seq}';
    final maxHp = 50 + level * 10;
    final opp = BotProfile.forLevel(level, difficulty: difficulty);
    final state = DuelState(
      id: id,
      turn: 0,
      playerHp: maxHp,
      oppHp: maxHp,
      maxHp: maxHp,
      deadlineAtMillis: nowMillis + turnSeconds * 1000,
      log: const [],
      status: DuelStatus.active,
      playerAttack: playerAttack,
      oppAttack: opp.attack,
      playerDefense: Map.unmodifiable(playerDefense),
      oppDefense: Map.unmodifiable(opp.defenseByZone),
    );
    _duels[id] = _DuelRecord(
      state: state,
      engine: BattleEngine(random: Random(seed)),
      random: Random(seed ^ 0x5f3a),
    );
    return state;
  }

  DuelState submitTurn(String id, TurnAction action, int nowMillis) {
    final rec = _settle(id, nowMillis);
    if (rec.state.isFinished) return rec.state;
    rec.state = _apply(rec, action, nowMillis);
    return rec.state;
  }

  DuelState getState(String id, int nowMillis) => _settle(id, nowMillis).state;

  _DuelRecord _settle(String id, int nowMillis) {
    final rec = _duels[id]!;
    while (!rec.state.isFinished && nowMillis >= rec.state.deadlineAtMillis) {
      rec.state = _apply(rec, defaultAction, rec.state.deadlineAtMillis);
    }
    return rec;
  }

  DuelState _apply(_DuelRecord rec, TurnAction playerAction, int nowMillis) {
    final s = rec.state;
    final oppAction = _oppAction(rec, playerAction.attackZone);

    final playerCrit = rec.random.nextDouble() < 0.15;
    final oppCrit = rec.random.nextDouble() < 0.15;
    final oppBlocked = oppAction.blockZone == playerAction.attackZone;
    final playerBlocked = playerAction.blockZone == oppAction.attackZone;

    final dmgToOpp = rec.engine.calcDamage(
      attack: s.playerAttack,
      defense: s.oppDefense[playerAction.attackZone] ?? 0,
      blocked: oppBlocked,
      crit: playerCrit,
    );
    final dmgToPlayer = rec.engine.calcDamage(
      attack: s.oppAttack,
      defense: s.playerDefense[oppAction.attackZone] ?? 0,
      blocked: playerBlocked,
      crit: oppCrit,
    );

    final newPlayerHp = (s.playerHp - dmgToPlayer).clamp(0, s.maxHp);
    final newOppHp = (s.oppHp - dmgToOpp).clamp(0, s.maxHp);
    final finished = newPlayerHp == 0 || newOppHp == 0;

    String hit(int dmg, bool blocked, bool crit) {
      if (dmg <= 0) return 'нет удара';
      final parts = <String>['−$dmg'];
      if (crit) parts.add('крит');
      if (blocked) parts.add('блок');
      return parts.join(', ');
    }

    final entry = 'Ход ${s.turn + 1}: '
        'Вы → ${zoneLabels[playerAction.attackZone]} (${hit(dmgToOpp, oppBlocked, playerCrit)}) · '
        'Соперник → ${zoneLabels[oppAction.attackZone]} (${hit(dmgToPlayer, playerBlocked, oppCrit)})';

    return s.copyWith(
      turn: s.turn + 1,
      playerHp: newPlayerHp,
      oppHp: newOppHp,
      deadlineAtMillis: nowMillis + turnSeconds * 1000,
      log: [entry, ...s.log].take(30).toList(),
      status: finished ? DuelStatus.finished : DuelStatus.active,
      playerWon: finished ? (newPlayerHp > 0) : null,
    );
  }

  TurnAction _oppAction(_DuelRecord rec, String lastPlayerAttack) {
    final attack = battleZones[rec.random.nextInt(battleZones.length)];
    final block = rec.random.nextDouble() < 0.7
        ? lastPlayerAttack
        : battleZones[rec.random.nextInt(battleZones.length)];
    return TurnAction(attackZone: attack, blockZone: block);
  }
}

class _DuelRecord {
  _DuelRecord({required this.state, required this.engine, required this.random});

  DuelState state;
  final BattleEngine engine;
  final Random random;
}