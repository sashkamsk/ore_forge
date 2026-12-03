import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../core/theme/forge_theme.dart';
import '../../data/db/save_repository.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';
import 'mining_bloc.dart';

class MineScreen extends StatefulWidget {
  const MineScreen({super.key});

  @override
  State<MineScreen> createState() => _MineScreenState();
}

class _MineScreenState extends State<MineScreen> {
  late MiningBloc _bloc;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _bloc = _create(context.read<AppBloc>().state.progress);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  MiningBloc _create(PlayerProgress progress) => MiningBloc(
        content: context.read<GameContent>(),
        clock: DateTime.now,
        repository: context.read<SaveRepository>(),
        initialProgress: progress,
      );

  @override
  void dispose() {
    _tick?.cancel();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listener: (context, app) {
        if (app.progress != _bloc.state.progress) {
          final next = _create(app.progress);
          _bloc.close();
          setState(() => _bloc = next);
        }
      },
      child: BlocProvider.value(
        value: _bloc,
        child: BlocListener<MiningBloc, MiningState>(
          listener: (context, state) {
            final app = context.read<AppBloc>();
            if (state.progress != app.state.progress) {
              app.add(AppProgressChanged(state.progress));
            }
          },
          child: const _MineView(),
        ),
      ),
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
          final cave = content.caves.firstWhere((c) => c.id == state.caveId);
          final canMine = state.progress.canAfford(cave.staminaCost);
          final chances = bloc.chancesFor(cave.id, state.progress.miningSkill);

          final regen = cfg.staminaRegenSeconds;
          final elapsed = DateTime.now()
              .difference(state.progress.staminaUpdatedAt)
              .inSeconds;
          final toNext = state.progress.stamina >= cfg.staminaMax
              ? 0
              : (regen - (elapsed % regen)).clamp(0, regen);

          return Scrollbar(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in content.caves)
                      ChoiceChip(
                        label: Text(c.name),
                        selected: c.id == state.caveId,
                        onSelected: state.progress.level >= c.unlockLevel
                            ? (_) =>
                                context.read<MiningBloc>().add(CaveSelected(c.id))
                            : null,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('⚡', style: TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Text('Выносливость',
                                style: Theme.of(context).textTheme.titleSmall),
                            const Spacer(),
                            Text(
                              '${state.progress.stamina} / ${cfg.staminaMax}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin: null,
                            end: state.progress.stamina / cfg.staminaMax,
                          ),
                          duration: const Duration(milliseconds: 300),
                          builder: (context, v, _) => ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: v,
                              minHeight: 10,
                              backgroundColor: ForgePalette.surfaceHigh,
                              valueColor: AlwaysStoppedAnimation(
                                canMine
                                    ? ForgePalette.ember
                                    : ForgePalette.warning,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          toNext == 0 ? 'Полный запас сил' : '+1 через ${toNext}с',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Уровень ${state.progress.level} · '
                  'опыт ${state.progress.xp} · '
                  'добыча ${state.progress.miningSkill}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const ValueKey('mine-dig-button'),
                  onPressed: canMine
                      ? () =>
                          context.read<MiningBloc>().add(const MinePressed())
                      : null,
                  icon: const Icon(Icons.construction),
                  label: Text(canMine
                      ? 'Копать (−${cave.staminaCost})'
                      : 'Восстановление ${toNext}с'),
                ),
                const SizedBox(height: 16),
                Text('Шансы жилы',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in chances.entries)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: ForgePalette.surfaceHigh,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Color(content.oresById[e.key]!.color)
                                .withOpacity(0.6),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 6,
                              backgroundColor:
                                  Color(content.oresById[e.key]!.color),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${content.oresById[e.key]!.name} '
                              '${(e.value * 100).toStringAsFixed(0)}%',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Склад', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final o in content.ores)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: ForgePalette.surface,
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: ForgePalette.outlineVariant),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 6,
                              backgroundColor: Color(o.color),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${o.name} ×${state.progress.oreCounts[o.id] ?? 0}',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Последняя добыча',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                if (state.log.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Пока пусто — накопай немного.'),
                  ),
                for (final entry in state.log)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 10,
                      backgroundColor: Color(entry.ore.color),
                    ),
                    title: Text(entry.ore.name),
                    trailing: entry.pityTriggered
                        ? const Text('PITY!',
                            style: TextStyle(
                                color: ForgePalette.warning,
                                fontWeight: FontWeight.w800))
                        : null,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}