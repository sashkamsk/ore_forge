import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/db/save_repository.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';
import '../../domain/services/mining_engine.dart';

class MiningLogEntry extends Equatable {
  const MiningLogEntry({required this.ore, required this.pityTriggered});

  final Ore ore;
  final bool pityTriggered;

  @override
  List<Object?> get props => [ore.id, pityTriggered];
}

abstract class MiningEvent extends Equatable {
  const MiningEvent();

  @override
  List<Object?> get props => [];
}

class CaveSelected extends MiningEvent {
  const CaveSelected(this.caveId);

  final String caveId;

  @override
  List<Object?> get props => [caveId];
}

class MinePressed extends MiningEvent {
  const MinePressed();
}

class MiningState extends Equatable {
  const MiningState({
    required this.progress,
    required this.caveId,
    required this.log,
  });

  final PlayerProgress progress;
  final String caveId;
  final List<MiningLogEntry> log;

  MiningState copyWith({
    PlayerProgress? progress,
    String? caveId,
    List<MiningLogEntry>? log,
  }) =>
      MiningState(
        progress: progress ?? this.progress,
        caveId: caveId ?? this.caveId,
        log: log ?? this.log,
      );

  @override
  List<Object?> get props => [progress, caveId, log];
}

class MiningBloc extends Bloc<MiningEvent, MiningState> {
  MiningBloc({
    required this.content,
    required this.clock,
    this.repository,
    PlayerProgress? initialProgress,
    int rngSeed = 20261201,
  })  : _engine = MiningEngine(content: content, random: Random(rngSeed)),
        super(
          MiningState(
            progress: initialProgress ??
                PlayerProgress.initial(
                  now: clock(),
                  rngSeed: rngSeed,
                  staminaMax: content.config.staminaMax,
                ),
            caveId: content.caves.first.id,
            log: const [],
          ),
        ) {
    on<CaveSelected>(_onCaveSelected);
    on<MinePressed>(_onMinePressed);
  }

  final GameContent content;
  final DateTime Function() clock;
  final SaveRepository? repository;
  final MiningEngine _engine;

  GameConfig get _config => content.config;

  Map<String, double> chancesFor(String caveId, int miningSkill) {
    final cave = content.caves.firstWhere((c) => c.id == caveId);
    return _engine.chances(cave, miningSkill);
  }

  void _onCaveSelected(CaveSelected event, Emitter<MiningState> emit) {
    emit(state.copyWith(caveId: event.caveId));
  }

  Future<void> _onMinePressed(
    MinePressed event,
    Emitter<MiningState> emit,
  ) async {
    final cave = content.caves.firstWhere((c) => c.id == state.caveId);
    final progress = state.progress.regenerateStamina(
      clock(),
      max: _config.staminaMax,
      regenSeconds: _config.staminaRegenSeconds,
    );

    if (!progress.canAfford(cave.staminaCost)) return;

    final outcome = _engine.mine(
      cave: cave,
      miningSkill: progress.miningSkill,
      pityCounter: progress.pityCounter,
    );

    final next = progress.afterMine(outcome: outcome, cave: cave);
    final entry = MiningLogEntry(
      ore: outcome.ore,
      pityTriggered: outcome.pityTriggered,
    );

    emit(state.copyWith(
      progress: next,
      log: [entry, ...state.log].take(20).toList(),
    ));

    await repository?.save(next);
  }
}