import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/db/save_repository.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';
import 'mining_bloc.dart';

class MineScreen extends StatelessWidget {
  const MineScreen({super.key, this.repository, this.initialProgress});

  final SaveRepository? repository;
  final PlayerProgress? initialProgress;

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    return BlocProvider(
      create: (_) => MiningBloc(
        content: content,
        clock: DateTime.now,
        repository: repository,
        initialProgress: initialProgress,
      ),
      child: const _MineView(),
    );
  }
}

class _MineView extends StatelessWidget {
  const _MineView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Шахта')),
      body: BlocBuilder<MiningBloc, MiningState>(
        builder: (context, state) {
          final bloc = context.read<MiningBloc>();
          final content = bloc.content;
          final cfg = content.config;
          final cave =
              content.caves.firstWhere((c) => c.id == state.caveId);
          final canMine = state.progress.canAfford(cave.staminaCost);
          final chances =
              bloc.chancesFor(cave.id, state.progress.miningSkill);
          final chancesText = chances.entries
              .map((e) =>
                  '${content.oresById[e.key]!.name} '
                  '${(e.value * 100).toStringAsFixed(0)}%')
              .join(' · ');

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final c in content.caves)
                    ChoiceChip(
                      label: Text(c.name),
                      selected: c.id == state.caveId,
                      onSelected: state.progress.level >= c.unlockLevel
                          ? (_) => context
                              .read<MiningBloc>()
                              .add(CaveSelected(c.id))
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: state.progress.stamina / cfg.staminaMax,
              ),
              const SizedBox(height: 4),
              Text('${state.progress.stamina} / ${cfg.staminaMax} выносливость'),
              const SizedBox(height: 8),
              Text(
                'Уровень ${state.progress.level} · '
                'опыт ${state.progress.xp} · '
                'добыча ${state.progress.miningSkill}',
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: canMine
                    ? () => context.read<MiningBloc>().add(const MinePressed())
                    : null,
                child: Text('Копать (−${cave.staminaCost})'),
              ),
              const SizedBox(height: 12),
              Text('Шансы: $chancesText'),
              const SizedBox(height: 16),
              const Text('Последняя добыча'),
              if (state.log.isEmpty)
                const Text('Пока пусто — накопай немного.'),
              for (final entry in state.log)
                ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 10,
                    backgroundColor: Color(int.parse(
                      'FF${entry.ore.colorHex.replaceFirst('#', '')}',
                      radix: 16,
                    )),
                  ),
                  title: Text(entry.ore.name),
                  trailing:
                      entry.pityTriggered ? const Text('PITY!') : null,
                ),
            ],
          );
        },
      ),
    );
  }
}