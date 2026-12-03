import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../core/app/app_bloc.dart';
import '../../data/db/save_repository.dart';
import '../../domain/models/forged_item.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';
import '../../domain/services/forging_engine.dart';

abstract class ForgeEvent extends Equatable {
  const ForgeEvent();
  @override
  List<Object?> get props => [];
}

class RecipeSelected extends ForgeEvent {
  const RecipeSelected(this.recipeId);
  final String recipeId;
  @override
  List<Object?> get props => [recipeId];
}

class PrimaryOreSelected extends ForgeEvent {
  const PrimaryOreSelected(this.oreId);
  final String oreId;
  @override
  List<Object?> get props => [oreId];
}

class ImpuritySelected extends ForgeEvent {
  const ImpuritySelected(this.oreId);
  final String? oreId;
  @override
  List<Object?> get props => [oreId];
}

class ImpurityShareChanged extends ForgeEvent {
  const ImpurityShareChanged(this.share);
  final double share;
  @override
  List<Object?> get props => [share];
}

class ForgePressed extends ForgeEvent {
  const ForgePressed();
}

class ForgeSynced extends ForgeEvent {
  const ForgeSynced({required this.progress, required this.items});
  final PlayerProgress progress;
  final List<ForgedItem> items;
  @override
  List<Object?> get props => [progress, items];
}

class ForgeState extends Equatable {
  const ForgeState({
    required this.progress,
    required this.recipeId,
    required this.primaryOreId,
    this.impurityOreId,
    required this.impurityShare,
    required this.items,
    this.lastOutcome,
  });

  final PlayerProgress progress;
  final String recipeId;
  final String primaryOreId;
  final String? impurityOreId;
  final double impurityShare;
  final List<ForgedItem> items;
  final ForgingOutcome? lastOutcome;

  ForgeState copyWith({
    PlayerProgress? progress,
    String? recipeId,
    String? primaryOreId,
    String? impurityOreId,
    double? impurityShare,
    List<ForgedItem>? items,
    ForgingOutcome? lastOutcome,
  }) =>
      ForgeState(
        progress: progress ?? this.progress,
        recipeId: recipeId ?? this.recipeId,
        primaryOreId: primaryOreId ?? this.primaryOreId,
        impurityOreId: impurityOreId ?? this.impurityOreId,
        impurityShare: impurityShare ?? this.impurityShare,
        items: items ?? this.items,
        lastOutcome: lastOutcome ?? this.lastOutcome,
      );

  @override
  List<Object?> get props =>
      [progress, recipeId, primaryOreId, impurityOreId, impurityShare, items, lastOutcome];
}

class ForgeBloc extends Bloc<ForgeEvent, ForgeState> {
  ForgeBloc({
    required this.content,
    this.repository,
    this.appBloc,
    PlayerProgress? initialProgress,
    int rngSeed = 20261201,
  })  : _engine = ForgingEngine(content: content, random: Random(rngSeed)),
        super(ForgeState(
          progress: initialProgress ??
              PlayerProgress.initial(
                now: DateTime.now(),
                rngSeed: rngSeed,
                staminaMax: content.config.staminaMax,
              ),
          recipeId: content.recipes.first.id,
          primaryOreId: content.ores.first.id,
          impurityShare: content.config.minImpurityShare,
          items: const [],
        )) {
    on<RecipeSelected>((e, emit) => emit(state.copyWith(recipeId: e.recipeId)));
    on<PrimaryOreSelected>((e, emit) => emit(state.copyWith(primaryOreId: e.oreId)));
    on<ImpuritySelected>((e, emit) => emit(state.copyWith(impurityOreId: e.oreId)));
    on<ImpurityShareChanged>((e, emit) => emit(state.copyWith(impurityShare: e.share)));
    on<ForgeSynced>((e, emit) {
      if (e.progress != state.progress || e.items != state.items) {
        emit(state.copyWith(progress: e.progress, items: e.items));
      }
    });
    on<ForgePressed>(_onForge);
  }

  final GameContent content;
  final SaveRepository? repository;
  final AppBloc? appBloc;
  final ForgingEngine _engine;

  GameConfig get _config => content.config;

  double chanceFor(ForgeState s) => _engine.successChance(
        recipe: content.recipesById[s.recipeId]!,
        primary: content.oresById[s.primaryOreId]!,
        forgingSkill: s.progress.forgingSkill,
      );

  ({int primary, int impurity}) neededFor(ForgeState s) {
    final recipe = content.recipesById[s.recipeId]!;
    final imp = s.impurityOreId == null
        ? 0
        : (recipe.oreQty *
                s.impurityShare.clamp(_config.minImpurityShare, _config.maxImpurityShare))
            .ceil();
    return (primary: recipe.oreQty - imp, impurity: imp);
  }

  bool canForge(ForgeState s) {
    final n = neededFor(s);
    final havePrimary = s.progress.oreCounts[s.primaryOreId] ?? 0;
    final haveImpurity =
        s.impurityOreId == null ? 0 : (s.progress.oreCounts[s.impurityOreId!] ?? 0);
    return havePrimary >= n.primary && haveImpurity >= n.impurity;
  }

  Future<void> _onForge(ForgePressed event, Emitter<ForgeState> emit) async {
    if (!canForge(state)) return;

    final recipe = content.recipesById[state.recipeId]!;
    final primary = content.oresById[state.primaryOreId]!;
    final impurity =
        state.impurityOreId == null ? null : content.oresById[state.impurityOreId!];
    final n = neededFor(state);

    final counts = Map<String, int>.from(state.progress.oreCounts);
    counts[primary.id] = (counts[primary.id] ?? 0) - n.primary;
    if (impurity != null) {
      counts[impurity.id] = (counts[impurity.id] ?? 0) - n.impurity;
    }

    final outcome = _engine.forge(
      recipe: recipe,
      primary: primary,
      impurity: impurity,
      impurityShare: state.impurityShare,
      forgingSkill: state.progress.forgingSkill,
    );

    if (outcome.refundOreQty > 0) {
      counts[primary.id] = (counts[primary.id] ?? 0) + outcome.refundOreQty;
    }

    var progress = state.progress.copy(oreCounts: counts);
    progress = progress.addXp(outcome.xpGained);
    if (outcome.success) {
      progress = progress.copy(forgingSkill: progress.forgingSkill + 1);
    }
    progress = progress.copy(rngCounter: progress.rngCounter + 1);

    var items = state.items;
    if (outcome.success) {
      final item = ForgedItem(
        id: const Uuid().v4(),
        recipeId: recipe.id,
        primaryOreId: primary.id,
        impurityOreId: impurity?.id,
        impurityShare: impurity == null ? 0 : state.impurityShare,
        qualityRoll: outcome.qualityRoll,
        colorArgb: outcome.itemColor,
        forgingSkill: state.progress.forgingSkill,
        createdAt: DateTime.now(),
      );
      items = [item, ...state.items];
      await repository?.insertItem(item);
    }

    await repository?.save(progress);
    emit(state.copyWith(progress: progress, items: items, lastOutcome: outcome));
    appBloc?.add(AppProgressChanged(progress));
    appBloc?.add(AppItemsChanged(items));
  }
}