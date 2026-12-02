import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/db/save_repository.dart';
import '../../domain/models/forged_item.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';

abstract class CharacterEvent extends Equatable {
  const CharacterEvent();
  @override
  List<Object?> get props => [];
}

class EquipItem extends CharacterEvent {
  const EquipItem(this.itemId, this.slot);
  final String itemId;
  final String slot;
  @override
  List<Object?> get props => [itemId, slot];
}

class UnequipItem extends CharacterEvent {
  const UnequipItem(this.slot);
  final String slot;
  @override
  List<Object?> get props => [slot];
}

class CharacterState extends Equatable {
  const CharacterState({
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
      if (item.equippedSlot != null) {
        map[item.equippedSlot!] = item;
      }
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
      defense[item.equippedSlot!] =
          (defense[item.equippedSlot!] ?? 0) + (recipe.defense * qualityMult).round();
    }
    return (attack: attack, defense: defense);
  }

  CharacterState copyWith({
    PlayerProgress? progress,
    List<ForgedItem>? items,
  }) =>
      CharacterState(
        progress: progress ?? this.progress,
        items: items ?? this.items,
        content: content,
      );

  @override
  List<Object?> get props => [progress, items];
}

class CharacterBloc extends Bloc<CharacterEvent, CharacterState> {
  CharacterBloc({
    required this.content,
    this.repository,
    PlayerProgress? initialProgress,
    List<ForgedItem>? initialItems,
  }) : super(
          CharacterState(
            progress: initialProgress ??
                PlayerProgress.initial(
                  now: DateTime.now(),
                  rngSeed: 20261201,
                  staminaMax: content.config.staminaMax,
                ),
            items: initialItems ?? const [],
            content: content,
          ),
        ) {
    on<EquipItem>(_onEquip);
    on<UnequipItem>(_onUnequip);
  }

  final GameContent content;
  final SaveRepository? repository;

  Future<void> _onEquip(EquipItem event, Emitter<CharacterState> emit) async {
    final item = state.items.firstWhere((i) => i.id == event.itemId);
    if (item.equippedSlot == event.slot) return;

    await repository?.equipItem(event.itemId, event.slot);
    final updatedItems = state.items.map((i) {
      if (i.id == event.itemId) {
        return ForgedItem(
          id: i.id, recipeId: i.recipeId, primaryOreId: i.primaryOreId,
          impurityOreId: i.impurityOreId, impurityShare: i.impurityShare,
          qualityRoll: i.qualityRoll, colorArgb: i.colorArgb,
          forgingSkill: i.forgingSkill, createdAt: i.createdAt,
          equippedSlot: event.slot,
        );
      }
      if (i.equippedSlot == event.slot) {
        return ForgedItem(
          id: i.id, recipeId: i.recipeId, primaryOreId: i.primaryOreId,
          impurityOreId: i.impurityOreId, impurityShare: i.impurityShare,
          qualityRoll: i.qualityRoll, colorArgb: i.colorArgb,
          forgingSkill: i.forgingSkill, createdAt: i.createdAt,
          equippedSlot: null,
        );
      }
      return i;
    }).toList();

    emit(state.copyWith(items: updatedItems));
  }

  Future<void> _onUnequip(UnequipItem event, Emitter<CharacterState> emit) async {
    await repository?.unequipItem(event.slot);
    final updatedItems = state.items.map((i) {
      if (i.equippedSlot == event.slot) {
        return ForgedItem(
          id: i.id, recipeId: i.recipeId, primaryOreId: i.primaryOreId,
          impurityOreId: i.impurityOreId, impurityShare: i.impurityShare,
          qualityRoll: i.qualityRoll, colorArgb: i.colorArgb,
          forgingSkill: i.forgingSkill, createdAt: i.createdAt,
          equippedSlot: null,
        );
      }
      return i;
    }).toList();
    emit(state.copyWith(items: updatedItems));
  }
}