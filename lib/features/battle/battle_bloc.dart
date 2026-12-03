import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../data/db/save_repository.dart';
import '../../domain/models/battle.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';
import '../../domain/services/battle_engine.dart';
import '../../domain/services/bot_profile.dart';

abstract class BattleEvent extends Equatable {
  const BattleEvent();
  @override
  List<Object?> get props => [];
}

class BattleStarted extends BattleEvent {
  const BattleStarted();
}

class BattleRestarted extends BattleEvent {
  const BattleRestarted();
}

class ArenaSelected extends BattleEvent {
  const ArenaSelected(this.arenaId);
  final String arenaId;
  @override
  List<Object?> get props => [arenaId];
}

class TurnSubmitted extends BattleEvent {
  const TurnSubmitted(this.action);
  final TurnAction action;
  @override
  List<Object?> get props => [action];
}

class BattleOutcomeDismissed extends BattleEvent {
  const BattleOutcomeDismissed();
}

class BattleStateModel extends Equatable {
  const BattleStateModel({
    this.battleState,
    this.outcome,
    required this.playerProgress,
    this.arenaId = 'arena_common',
  });

  final BattleState? battleState;
  final BattleOutcome? outcome;
  final PlayerProgress playerProgress;
  final String arenaId;

  BattleStateModel copyWith({
    BattleState? battleState,
    BattleOutcome? outcome,
    bool clearOutcome = false,
    PlayerProgress? playerProgress,
    String? arenaId,
  }) =>
      BattleStateModel(
        battleState: battleState ?? this.battleState,
        outcome: clearOutcome ? null : (outcome ?? this.outcome),
        playerProgress: playerProgress ?? this.playerProgress,
        arenaId: arenaId ?? this.arenaId,
      );

  @override
  List<Object?> get props => [battleState, outcome, playerProgress, arenaId];
}

class BattleBloc extends Bloc<BattleEvent, BattleStateModel> {
  BattleBloc({
    required this.content,
    this.repository,
    this.appBloc,
    int rngSeed = 20261201,
  })  : _engine = BattleEngine(random: Random(rngSeed)),
        super(BattleStateModel(
          playerProgress: appBloc?.state.progress ??
              PlayerProgress.initial(
                now: DateTime.now(),
                rngSeed: rngSeed,
                staminaMax: content.config.staminaMax,
              ),
        )) {
    on<BattleStarted>(_onStart);
    on<BattleRestarted>(_onStart);
    on<ArenaSelected>((e, emit) {
      if (e.arenaId != state.arenaId) emit(state.copyWith(arenaId: e.arenaId));
    });
    on<TurnSubmitted>(_onTurn);
    on<BattleOutcomeDismissed>(
        (e, emit) => emit(state.copyWith(clearOutcome: true)));
  }

  final GameContent content;
  final SaveRepository? repository;
  final AppBloc? appBloc;
  final BattleEngine _engine;

  Arena _arenaById(String id) {
    final found = content.arenasById[id];
    if (found != null) return found;
    return content.arenas.isEmpty ? Arena.fallback : content.arenas.first;
  }

  /// Если выбранная арена ещё закрыта — берём лучшую из открытых.
  Arena _arenaForLevel(String id, int level) {
    final arena = _arenaById(id);
    if (level >= arena.unlockLevel) return arena;
    final unlocked = content.arenas.where((a) => a.unlockLevel <= level);
    if (unlocked.isEmpty) return Arena.fallback;
    return unlocked
        .reduce((a, b) => a.unlockLevel >= b.unlockLevel ? a : b);
  }

  void _onStart(BattleEvent event, Emitter<BattleStateModel> emit) {
    final progress = appBloc?.state.progress ?? state.playerProgress;
    final stats = appBloc?.state.stats ?? (attack: 0, defense: <String, int>{});
    final level = progress.level;

    final arena = _arenaForLevel(state.arenaId, level);
    final bot = BotProfile.forLevel(level, difficulty: arena.difficulty);
    final playerMax = 50 + level * 10;

    final battle = BattleState(
      playerHp: playerMax,
      botHp: bot.hp,
      playerMaxHp: playerMax,
      botMaxHp: bot.hp,
      turn: 0,
      log: const [],
      playerDefenseByZone: stats.defense,
      botDefenseByZone: bot.defenseByZone,
      playerAttack: stats.attack,
      botAttack: bot.attack,
    );

    emit(state.copyWith(
      battleState: battle,
      clearOutcome: true,
      playerProgress: progress,
      arenaId: arena.id,
    ));
  }

  Future<void> _onTurn(TurnSubmitted event, Emitter<BattleStateModel> emit) async {
    final current = state.battleState;
    if (current == null || current.isFinished || state.outcome != null) return;

    final next = _engine.resolveTurn(current, event.action);
    emit(state.copyWith(battleState: next));

    if (next.isFinished) {
      final won = next.isPlayerAlive && !next.isBotAlive;
      final arena = _arenaById(state.arenaId);
      final xp = won ? arena.xpWin : arena.xpLose;
      final base = appBloc?.state.progress ?? state.playerProgress;
      final updated = base.addXp(xp);
      await repository?.save(updated);
      appBloc?.add(AppProgressChanged(updated));
      emit(state.copyWith(
        playerProgress: updated,
        outcome: BattleOutcome(playerWon: won, xpGained: xp, turns: next.turn),
      ));
    }
  }
}