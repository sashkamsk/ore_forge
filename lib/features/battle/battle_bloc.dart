import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/battle.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';
import '../../domain/services/battle_engine.dart';

abstract class BattleEvent extends Equatable {
  const BattleEvent();
  @override
  List<Object?> get props => [];
}

class BattleStarted extends BattleEvent {
  const BattleStarted({
    required this.playerAttack,
    required this.playerDefenseByZone,
  });
  final int playerAttack;
  final Map<String, int> playerDefenseByZone;
  @override
  List<Object?> get props => [playerAttack, playerDefenseByZone];
}

class TurnSubmitted extends BattleEvent {
  const TurnSubmitted(this.action);
  final TurnAction action;
  @override
  List<Object?> get props => [action];
}

class BattleFinished extends BattleEvent {
  const BattleFinished();
}

class BattleStateModel extends Equatable {
  const BattleStateModel({
    this.battleState,
    this.outcome,
    required this.playerProgress,
  });

  final BattleState? battleState;
  final BattleOutcome? outcome;
  final PlayerProgress playerProgress;

  BattleStateModel copyWith({
    BattleState? battleState,
    BattleOutcome? outcome,
    PlayerProgress? playerProgress,
  }) =>
      BattleStateModel(
        battleState: battleState ?? this.battleState,
        outcome: outcome ?? this.outcome,
        playerProgress: playerProgress ?? this.playerProgress,
      );

  @override
  List<Object?> get props => [battleState, outcome, playerProgress];
}

class BattleBloc extends Bloc<BattleEvent, BattleStateModel> {
  BattleBloc({
    required this.content,
    PlayerProgress? initialProgress,
    int rngSeed = 20261201,
  })  : _engine = BattleEngine(random: Random(rngSeed)),
        super(BattleStateModel(
          playerProgress: initialProgress ??
              PlayerProgress.initial(
                now: DateTime.now(),
                rngSeed: rngSeed,
                staminaMax: content.config.staminaMax,
              ),
        )) {
    on<BattleStarted>(_onStarted);
    on<TurnSubmitted>(_onTurn);
    on<BattleFinished>(_onFinished);
  }

  final GameContent content;
  final BattleEngine _engine;

  void _onStarted(BattleStarted event, Emitter<BattleStateModel> emit) {
    final botHp = 30 + (state.playerProgress.level * 5);
    final botAttack = 5 + state.playerProgress.level;
    final botDefense = {
      'head': 2, 'torso': 4, 'arms': 2, 'legs': 2,
    };

    final battleState = BattleState(
      playerHp: 50 + (state.playerProgress.level * 10),
      botHp: botHp,
      playerMaxHp: 50 + (state.playerProgress.level * 10),
      botMaxHp: botHp,
      turn: 0,
      log: const [],
      playerDefenseByZone: event.playerDefenseByZone,
      botDefenseByZone: botDefense,
      playerAttack: event.playerAttack,
      botAttack: botAttack,
    );

    emit(state.copyWith(battleState: battleState, outcome: null));
  }

  void _onTurn(TurnSubmitted event, Emitter<BattleStateModel> emit) {
    if (state.battleState == null || state.battleState!.isFinished) return;
    final newState = _engine.resolveTurn(state.battleState!, event.action);
    emit(state.copyWith(battleState: newState));
  }

  void _onFinished(BattleFinished event, Emitter<BattleStateModel> emit) {
    if (state.battleState == null) return;
    final won = state.battleState!.isPlayerAlive && !state.battleState!.isBotAlive;
    final xp = won ? 50 : 10;
    final newProgress = state.playerProgress.addXp(xp);
    emit(state.copyWith(
      outcome: BattleOutcome(playerWon: won, xpGained: xp, turns: state.battleState!.turn),
      playerProgress: newProgress,
    ));
  }
}