import 'dart:math';

import '../models/battle.dart';

class BattleEngine {
  BattleEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const _zones = ['head', 'torso', 'arms', 'legs'];
  static const _k = 10.0; // Коэффициент митигации

  double mitig(int armor) => armor / (armor + _k);

  int calcDamage({
    required int attack,
    required int defense,
    required bool blocked,
  }) {
    final base = attack * (blocked ? 0.3 : 1.0);
    final mitigated = base * (1 - mitig(defense));
    return mitigated.round();
  }

  TurnAction botAction(BattleState state) {
    // Простая эвристика: атакует случайную зону, блокирует ту, где меньше защиты
    final attackZone = _zones[_random.nextInt(_zones.length)];
    final blockZone = _zones.reduce((a, b) =>
        (state.botDefenseByZone[a] ?? 0) < (state.botDefenseByZone[b] ?? 0) ? a : b);
    return TurnAction(attackZone: attackZone, blockZone: blockZone);
  }

  BattleState resolveTurn(BattleState state, TurnAction playerAction) {
    final botAction = this.botAction(state);

    // Игрок атакует бота
    final botBlock = botAction.blockZone == playerAction.attackZone;
    final botDefense = state.botDefenseByZone[playerAction.attackZone] ?? 0;
    final dmgToBot = calcDamage(
      attack: state.playerAttack,
      defense: botDefense,
      blocked: botBlock,
    );

    // Бот атакует игрока
    final playerBlock = playerAction.blockZone == botAction.attackZone;
    final playerDefense = state.playerDefenseByZone[botAction.attackZone] ?? 0;
    final dmgToPlayer = calcDamage(
      attack: state.botAttack,
      defense: playerDefense,
      blocked: playerBlock,
    );

    final newPlayerHp = (state.playerHp - dmgToPlayer).clamp(0, state.playerMaxHp);
    final newBotHp = (state.botHp - dmgToBot).clamp(0, state.botMaxHp);

    final logEntry = 'Ход ${state.turn + 1}: '
        'Вы → ${playerAction.attackZone} (${botBlock ? 'блок' : '-$dmgToBot'}), '
        'Бот → ${botAction.attackZone} (${playerBlock ? 'блок' : '-$dmgToPlayer'})';

    return state.copyWith(
      playerHp: newPlayerHp,
      botHp: newBotHp,
      turn: state.turn + 1,
      log: [logEntry, ...state.log].take(20).toList(),
    );
  }

  BattleOutcome resolveBattle({
    required BattleState initialState,
    required List<TurnAction> playerActions,
  }) {
    var state = initialState;
    for (final action in playerActions) {
      if (state.isFinished) break;
      state = resolveTurn(state, action);
    }
    final won = state.isPlayerAlive && !state.isBotAlive;
    return BattleOutcome(
      playerWon: won,
      xpGained: won ? 50 : 10,
      turns: state.turn,
    );
  }
}