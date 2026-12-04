import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../data/db/save_repository.dart';
import '../../data/net/duel_client.dart';
import '../../domain/models/battle.dart';
import '../../domain/models/duel.dart';
import '../../domain/models/game_content.dart';

abstract class DuelEvent extends Equatable {
  const DuelEvent();
  @override
  List<Object?> get props => [];
}

class DuelCreateRequested extends DuelEvent {
  const DuelCreateRequested();
}

class DuelTurnSubmitted extends DuelEvent {
  const DuelTurnSubmitted(this.action);
  final TurnAction action;
  @override
  List<Object?> get props => [action];
}

class DuelTicked extends DuelEvent {
  const DuelTicked(this.nowMillis);
  final int nowMillis;
  @override
  List<Object?> get props => [nowMillis];
}

class DuelCircleSelected extends DuelEvent {
  const DuelCircleSelected(this.arenaId);
  final String arenaId;
  @override
  List<Object?> get props => [arenaId];
}

class DuelUiState extends Equatable {
  const DuelUiState({
    this.duel,
    this.secondsLeft = 0,
    this.awarded = false,
    this.arenaId = 'arena_common',
  });

  final DuelState? duel;
  final int secondsLeft;
  final bool awarded;
  final String arenaId;

  DuelUiState copyWith({
    DuelState? duel,
    int? secondsLeft,
    bool? awarded,
    String? arenaId,
  }) =>
      DuelUiState(
        duel: duel ?? this.duel,
        secondsLeft: secondsLeft ?? this.secondsLeft,
        awarded: awarded ?? this.awarded,
        arenaId: arenaId ?? this.arenaId,
      );

  @override
  List<Object?> get props => [duel, secondsLeft, awarded, arenaId];
}

class DuelBloc extends Bloc<DuelEvent, DuelUiState> {
  DuelBloc({
    required this.client,
    required this.appBloc,
    this.repository,
    this.turnSeconds = 20,
  }) : super(const DuelUiState()) {
    on<DuelCreateRequested>(_onCreate);
    on<DuelTurnSubmitted>(_onSubmit);
    on<DuelTicked>(_onTick);
    on<DuelCircleSelected>(_onCircle);
  }

  /// Базовая награда дуэли на круге ×1.00.
  static const baseXpWin = 80;
  static const baseXpLose = 15;

  final DuelClient client;
  final AppBloc appBloc;
  final SaveRepository? repository;
  final int turnSeconds;

  GameContent get _content => appBloc.state.content;

  static int xpFor(Arena arena, bool won) => won
      ? (baseXpWin * arena.difficulty).round()
      : (baseXpLose * arena.difficulty).round();

  Arena arenaById(String id) {
    final found = _content.arenasById[id];
    if (found != null) return found;
    final list = _content.arenas;
    return list.isEmpty ? Arena.fallback : list.first;
  }

  /// Если выбранный круг ещё закрыт уровнем — берём лучший из открытых.
  Arena arenaForLevel(String id, int level) {
    final arena = arenaById(id);
    if (level >= arena.unlockLevel) return arena;
    final unlocked = _content.arenas.where((a) => a.unlockLevel <= level);
    if (unlocked.isEmpty) return Arena.fallback;
    return unlocked.reduce((a, b) => a.unlockLevel >= b.unlockLevel ? a : b);
  }

  void _onCircle(DuelCircleSelected event, Emitter<DuelUiState> emit) {
    final duel = state.duel;
    if (duel != null && !duel.isFinished) return;
    if (event.arenaId != state.arenaId) {
      emit(state.copyWith(arenaId: event.arenaId));
    }
  }

  Future<void> _onCreate(DuelCreateRequested event, Emitter<DuelUiState> emit) async {
    final stats = appBloc.state.stats;
    final level = appBloc.state.progress.level;
    final arena = arenaForLevel(state.arenaId, level);
    final duel = await client.create(
      playerAttack: stats.attack,
      playerDefense: stats.defense,
      seed: appBloc.state.progress.rngSeed + appBloc.state.progress.rngCounter,
      level: level,
      difficulty: arena.difficulty,
    );
    emit(state.copyWith(duel: duel, awarded: false, arenaId: arena.id));
  }

  Future<void> _onSubmit(DuelTurnSubmitted event, Emitter<DuelUiState> emit) async {
    final duel = state.duel;
    if (duel == null || duel.isFinished) return;
    final next = await client.submit(duel.id, event.action);
    await _emitWithReward(next, emit);
  }

  Future<void> _onTick(DuelTicked event, Emitter<DuelUiState> emit) async {
    final duel = state.duel;
    if (duel == null) return;
    final settled = duel.isFinished ? duel : await client.get(duel.id);
    await _emitWithReward(settled, emit, nowMillis: event.nowMillis);
  }

  Future<void> _emitWithReward(
    DuelState duel,
    Emitter<DuelUiState> emit, {
    int? nowMillis,
  }) async {
    final left = nowMillis == null
        ? state.secondsLeft
        : ((duel.deadlineAtMillis - nowMillis) / 1000).ceil().clamp(0, turnSeconds);

    if (duel.isFinished && !state.awarded) {
      final won = duel.playerWon == true;
      final xp = xpFor(arenaById(state.arenaId), won);
      final updated = appBloc.state.progress.addXp(xp);
      await repository?.save(updated);
      appBloc.add(AppProgressChanged(updated));
      emit(state.copyWith(duel: duel, secondsLeft: 0, awarded: true));
      return;
    }
    emit(state.copyWith(duel: duel, secondsLeft: left));
  }
}