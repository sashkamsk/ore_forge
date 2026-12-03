import 'dart:math';

import '../models/battle.dart';

class BattleEngine {
  BattleEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const _k = 10.0;
  static const _critChance = 0.15;
  static const _critMult = 1.6;
  static const _blockMult = 0.35;

  double mitig(int armor) => armor / (armor + _k);

  int calcDamage({
    required int attack,
    required int defense,
    required bool blocked,
    bool crit = false,
  }) {
    if (attack <= 0) return 0;
    final base = attack * (blocked ? _blockMult : 1.0) * (crit ? _critMult : 1.0);
    final mitigated = base * (1 - mitig(defense));
    return max(1, mitigated.round());
  }

  TurnAction botAction(BattleState state, String? lastPlayerAttack) {
    final attackZone = battleZones[_random.nextInt(battleZones.length)];
    String blockZone;
    if (lastPlayerAttack != null && _random.nextDouble() < 0.7) {
      blockZone = lastPlayerAttack;
    } else {
      blockZone = battleZones[_random.nextInt(battleZones.length)];
    }
    return TurnAction(attackZone: attackZone, blockZone: blockZone);
  }

  BattleState resolveTurn(BattleState state, TurnAction playerAction) {
    final bot = botAction(state, playerAction.attackZone);

    final playerCrit = _random.nextDouble() < _critChance;
    final botCrit = _random.nextDouble() < _critChance;

    final botBlocked = bot.blockZone == playerAction.attackZone;
    final playerBlocked = playerAction.blockZone == bot.attackZone;

    final dmgToBot = calcDamage(
      attack: state.playerAttack,
      defense: state.botDefenseByZone[playerAction.attackZone] ?? 0,
      blocked: botBlocked,
      crit: playerCrit,
    );
    final dmgToPlayer = calcDamage(
      attack: state.botAttack,
      defense: state.playerDefenseByZone[bot.attackZone] ?? 0,
      blocked: playerBlocked,
      crit: botCrit,
    );

    final newPlayerHp = (state.playerHp - dmgToPlayer).clamp(0, state.playerMaxHp);
    final newBotHp = (state.botHp - dmgToBot).clamp(0, state.botMaxHp);

    String hit(int dmg, bool blocked, bool crit) {
      if (dmg <= 0) return 'нет удара';
      final parts = <String>['−$dmg'];
      if (crit) parts.add('крит');
      if (blocked) parts.add('блок');
      return parts.join(', ');
    }

    final entry = 'Ход ${state.turn + 1}: '
        'Вы → ${zoneLabels[playerAction.attackZone]} (${hit(dmgToBot, botBlocked, playerCrit)}) · '
        'Бот → ${zoneLabels[bot.attackZone]} (${hit(dmgToPlayer, playerBlocked, botCrit)})';

    return state.copyWith(
      playerHp: newPlayerHp,
      botHp: newBotHp,
      turn: state.turn + 1,
      log: [entry, ...state.log].take(30).toList(),
      playerDealt: dmgToBot,
      botDealt: dmgToPlayer,
      playerBlocked: botBlocked,
      botBlocked: playerBlocked,
      playerCrit: playerCrit,
      botCrit: botCrit,
    );
  }
}