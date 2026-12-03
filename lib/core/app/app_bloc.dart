import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/db/save_repository.dart';
import '../../domain/models/forged_item.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';

abstract class AppEvent extends Equatable {
  const AppEvent();
  @override
  List<Object?> get props => [];
}

class AppLoaded extends AppEvent {
  const AppLoaded({required this.progress, required this.items});
  final PlayerProgress progress;
  final List<ForgedItem> items;
  @override
  List<Object?> get props => [progress, items];
}

class AppProgressChanged extends AppEvent {
  const AppProgressChanged(this.progress);
  final PlayerProgress progress;
  @override
  List<Object?> get props => [progress];
}

class AppItemsChanged extends AppEvent {
  const AppItemsChanged(this.items);
  final List<ForgedItem> items;
  @override
  List<Object?> get props => [items];
}

class AppState extends Equatable {
  const AppState({
    required this.progress,
    required this.items,
    required this.content,
  });

  final PlayerProgress progress;
  final List<ForgedItem> items;
  final GameContent content;

  Map<String, ForgedItem> get equippedBySlot {
    final map = <String, ForgedItem>{};
    for (final item in items) {
      if (item.equippedSlot != null) map[item.equippedSlot!] = item;
    }
    return map;
  }

  ({int attack, Map<String, int> defense}) get stats {
    int attack = 0;
    final defense = <String, int>{};
    for (final item in items) {
      if (item.equippedSlot == null) continue;
      final recipe = content.recipesById[item.recipeId];
      if (recipe == null) continue;
      final qualityMult = 1.0 + item.qualityRoll / 1000.0;
      attack += (recipe.attack * qualityMult).round();
      final def = (recipe.defense * qualityMult).round();
      if (def > 0) {
        defense[item.equippedSlot!] = (defense[item.equippedSlot!] ?? 0) + def;
      }
    }
    return (attack: attack, defense: defense);
  }

  AppState copyWith({PlayerProgress? progress, List<ForgedItem>? items}) =>
      AppState(
        progress: progress ?? this.progress,
        items: items ?? this.items,
        content: content,
      );

  @override
  List<Object?> get props => [progress, items];
}

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc({required this.content, this.repository})
      : super(AppState(
          progress: PlayerProgress.initial(
            now: DateTime.now(),
            rngSeed: 20261201,
            staminaMax: content.config.staminaMax,
          ),
          items: const [],
          content: content,
        )) {
    on<AppLoaded>((e, emit) => emit(state.copyWith(progress: e.progress, items: e.items)));
    on<AppProgressChanged>((e, emit) {
      if (e.progress != state.progress) emit(state.copyWith(progress: e.progress));
    });
    on<AppItemsChanged>((e, emit) {
      if (e.items != state.items) emit(state.copyWith(items: e.items));
    });
  }

  final GameContent content;
  final SaveRepository? repository;
}