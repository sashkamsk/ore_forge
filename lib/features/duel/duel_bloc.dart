import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../data/db/save_repository.dart';
import '../../data/net/duel_client.dart';
import '../../domain/models/battle.dart';
import '../../domain/models/duel.dart';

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

class DuelUiState extends Equatable {
  const DuelUiState({this.duel, this.secondsLeft = 0, this.awarded = false});

  final DuelState? duel;
  final int secondsLeft;
  final bool awarded;

  DuelUiState copyWith({DuelState? duel, int? secondsLeft, bool? awarded}) =>
      DuelUiState(
        duel: duel ?? this.duel,
        secondsLeft: secondsLeft ?? this.secondsLeft,
        awarded: awarded ?? this.awarded,
      );

  @override
  List<Object?> get props => [duel, secondsLeft, awarded];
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
  }

  final DuelClient client;
  final AppBloc appBloc;
  final SaveRepository? repository;
  final int turnSeconds;

  Future<void> _onCreate(DuelCreateRequested event, Emitter<DuelUiState> emit) async {
    final stats = appBloc.state.stats;
    final duel = await client.create(
      playerAttack: stats.attack,
      playerDefense: stats.defense,
      seed: appBloc.state.progress.rngSeed + appBloc.state.progress.rngCounter,
      level: appBloc.state.progress.level,
    );
    emit(state.copyWith(duel: duel, awarded: false));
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
      final xp = duel.playerWon == true ? 80 : 15;
      final updated = appBloc.state.progress.addXp(xp);
      await repository?.save(updated);
      appBloc.add(AppProgressChanged(updated));
      emit(state.copyWith(duel: duel, secondsLeft: 0, awarded: true));
      return;
    }
    emit(state.copyWith(duel: duel, secondsLeft: left));
  }
}