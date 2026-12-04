import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../data/db/save_repository.dart';
import '../../domain/models/game_content.dart';
import '../../domain/services/forging_engine.dart';
import 'forge_bloc.dart';

class ForgeScreen extends StatelessWidget {
  const ForgeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    final appState = context.read<AppBloc>().state;
    final repository = context.read<SaveRepository>();
    final appBloc = context.read<AppBloc>();
    return BlocProvider(
      create: (_) => ForgeBloc(
        content: content,
        repository: repository,
        appBloc: appBloc,
        initialProgress: appState.progress,
      ),
      child: BlocListener<AppBloc, AppState>(
        listener: (context, app) {
          final forge = context.read<ForgeBloc>();
          if (app.progress != forge.state.progress || app.items != forge.state.items) {
            forge.add(ForgeSynced(progress: app.progress, items: app.items));
          }
        },
        child: const _ForgeView(),
      ),
    );
  }
}

class _ForgeView extends StatelessWidget {
  const _ForgeView();

  static const _groups = [
    ('weapon', 'Оружие'),
    ('head', 'Голова'),
    ('torso', 'Корпус'),
    ('arms', 'Руки'),
    ('legs', 'Ноги'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Кузня')),
      body: BlocBuilder<ForgeBloc, ForgeState>(
        builder: (context, state) {
          final bloc = context.read<ForgeBloc>();
          final content = bloc.content;
          final cfg = content.config;
          final primary = content.oresById[state.primaryOreId]!;
          final impurity = state.impurityOreId == null
              ? null
              : content.oresById[state.impurityOreId!];
          final needed = bloc.neededFor(state);
          final can = bloc.canForge(state);
          final chance = bloc.chanceFor(state);

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              const Text('Рецепт', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              for (final group in _groups) ...[
                Text(group.$2,
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in content.recipes
                        .where((e) => e.slot == group.$1))
                      ChoiceChip(
                        label: Text(r.name),
                        selected: r.id == state.recipeId,
                        onSelected: (_) => context
                            .read<ForgeBloc>()
                            .add(RecipeSelected(r.id)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              const Text('Основная руда',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final o in content.ores)
                    ChoiceChip(
                      label: Text('${o.name} ×${state.progress.oreCounts[o.id] ?? 0}'),
                      selected: o.id == state.primaryOreId,
                      onSelected: (_) =>
                          context.read<ForgeBloc>().add(PrimaryOreSelected(o.id)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Примесь', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('нет'),
                    selected: state.impurityOreId == null,
                    onSelected: (_) =>
                        context.read<ForgeBloc>().add(const ImpuritySelected(null)),
                  ),
                  for (final o in content.ores)
                    ChoiceChip(
                      label: Text(o.name),
                      selected: o.id == state.impurityOreId,
                      onSelected: (_) =>
                          context.read<ForgeBloc>().add(ImpuritySelected(o.id)),
                    ),
                ],
              ),
              if (impurity != null) ...[
                Slider(
                  value: state.impurityShare
                      .clamp(cfg.minImpurityShare, cfg.maxImpurityShare)
                      .toDouble(),
                  min: cfg.minImpurityShare,
                  max: cfg.maxImpurityShare,
                  divisions: 4,
                  label: '${(state.impurityShare * 100).round()}%',
                  onChanged: (v) =>
                      context.read<ForgeBloc>().add(ImpurityShareChanged(v)),
                ),
              ],
              const SizedBox(height: 8),
              Text('Шанс успеха: ${(chance * 100).round()}%'),
              Text('Нужно: ${primary.name} ×${needed.primary}'
                  '${impurity == null ? '' : ' + ${impurity.name} ×${needed.impurity}'}'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: can
                    ? () => context.read<ForgeBloc>().add(const ForgePressed())
                    : null,
                child: const Text('Ковать'),
              ),
              if (state.lastOutcome != null)
                _OutcomeBanner(outcome: state.lastOutcome!),
              const SizedBox(height: 16),
              Text('Изделия (${state.items.length})'),
              if (state.items.isEmpty) const Text('Пока ничего не выковано.'),
              for (final item in state.items)
                ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 10,
                    backgroundColor: Color(item.colorArgb),
                  ),
                  title: Text(content.recipesById[item.recipeId]!.name),
                  subtitle: Text(content.oresById[item.primaryOreId]!.name +
                      (item.impurityOreId == null
                          ? ''
                          : ' + ${content.oresById[item.impurityOreId!]!.name}')),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _OutcomeBanner extends StatelessWidget {
  const _OutcomeBanner({required this.outcome});

  final ForgingOutcome outcome;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Color(outcome.itemColor),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(outcome.success
                ? 'Изделие готово!'
                : 'Провал. Возвращено руды: ${outcome.refundOreQty}'),
          ),
        ],
      ),
    );
  }
}