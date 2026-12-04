import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../core/theme/forge_theme.dart';
import '../../data/db/save_repository.dart';
import '../../data/net/duel_client.dart';
import '../../domain/models/battle.dart';
import '../../domain/models/game_content.dart';
import 'duel_bloc.dart';

class DuelScreen extends StatelessWidget {
  const DuelScreen({super.key, this.client});

  final DuelClient? client;

  @override
  Widget build(BuildContext context) {
    final appBloc = context.read<AppBloc>();
    final repository = context.read<SaveRepository>();
    return BlocProvider(
      create: (_) => DuelBloc(
        client: client ?? LocalDuelClient(),
        appBloc: appBloc,
        repository: repository,
      ),
      child: const _DuelView(),
    );
  }
}

class _DuelView extends StatefulWidget {
  const _DuelView();

  @override
  State<_DuelView> createState() => _DuelViewState();
}

class _DuelViewState extends State<_DuelView> {
  Timer? _tick;
  String _attackZone = 'torso';
  String _blockZone = 'head';

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        context.read<DuelBloc>().add(DuelTicked(DateTime.now().millisecondsSinceEpoch));
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    return Scaffold(
      appBar: AppBar(title: const Text('Дуэли')),
      body: BlocBuilder<DuelBloc, DuelUiState>(
        builder: (context, state) {
          final duel = state.duel;
          if (duel == null) return const _CreateCard();

          final arena =
              content.arenasById[state.arenaId] ?? Arena.fallback;

          return Scrollbar(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
              children: [
                Text(
                  '${arena.name} · сила соперника ×${arena.difficulty.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _HpColumn(
                        label: 'Вы',
                        hp: duel.playerHp,
                        max: duel.maxHp,
                        color: ForgePalette.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _HpColumn(
                        label: 'Соперник',
                        hp: duel.oppHp,
                        max: duel.maxHp,
                        color: ForgePalette.danger,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (!duel.isFinished)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: ForgePalette.surfaceHigh,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: state.secondsLeft <= 5
                            ? ForgePalette.danger
                            : ForgePalette.outlineVariant,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.timer,
                            color: state.secondsLeft <= 5
                                ? ForgePalette.danger
                                : ForgePalette.warning),
                        const SizedBox(width: 10),
                        Text(
                          'Ход ${duel.turn + 1} · осталось ${state.secondsLeft}с',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const Spacer(),
                        Text('иначе авто-ход',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Text('Атаковать', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                _ZoneChips(
                  selected: _attackZone,
                  armor: duel.oppDefense,
                  enabled: !duel.isFinished,
                  onSelected: (z) => setState(() => _attackZone = z),
                ),
                const SizedBox(height: 12),
                Text('Блокировать', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                _ZoneChips(
                  selected: _blockZone,
                  armor: duel.playerDefense,
                  enabled: !duel.isFinished,
                  onSelected: (z) => setState(() => _blockZone = z),
                ),
                const SizedBox(height: 16),
                if (!duel.isFinished)
                  FilledButton.icon(
                    onPressed: () => context.read<DuelBloc>().add(
                          DuelTurnSubmitted(
                            TurnAction(attackZone: _attackZone, blockZone: _blockZone),
                          ),
                        ),
                    icon: const Icon(Icons.flash_on),
                    label: const Text('Отправить ход'),
                  )
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            duel.playerWon == true
                                ? '🏆 Дуэль выиграна'
                                : '💀 Дуэль проиграна',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            duel.playerWon == true
                                ? 'Награда: +${DuelBloc.xpFor(arena, true)} опыта'
                                : 'Утешение: +${DuelBloc.xpFor(arena, false)} опыта',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () => context
                                .read<DuelBloc>()
                                .add(const DuelCreateRequested()),
                            icon: const Icon(Icons.restart_alt),
                            label: const Text('Новая дуэль'),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Text('Лог дуэли', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                if (duel.log.isEmpty) const Text('Ожидание первого хода…'),
                for (final entry in duel.log)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(entry, style: Theme.of(context).textTheme.bodySmall),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CreateCard extends StatelessWidget {
  const _CreateCard();

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    return BlocBuilder<DuelBloc, DuelUiState>(
      builder: (context, duelState) {
        final arenas = content.effectiveArenas;
        final selected =
            content.arenasById[duelState.arenaId] ?? Arena.fallback;
        return BlocBuilder<AppBloc, AppState>(
          builder: (context, app) {
            final stats = app.stats;
            final level = app.progress.level;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🏟', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 12),
                    Text('Асинхронные дуэли',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      'На ход даётся 20 секунд. Не успел — сервер применит авто-ход.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Text('Круг', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final arena in arenas)
                          ChoiceChip(
                            label: Text(level >= arena.unlockLevel
                                ? arena.name
                                : '${arena.name} · ур. ${arena.unlockLevel}'),
                            selected: arena.id == selected.id,
                            onSelected: level >= arena.unlockLevel
                                ? (_) => context
                                    .read<DuelBloc>()
                                    .add(DuelCircleSelected(arena.id))
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Сила соперника ×${selected.difficulty.toStringAsFixed(2)}'
                      ' · победа +${DuelBloc.xpFor(selected, true)} опыта',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Text('Атака ${stats.attack}',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: stats.attack > 0
                          ? () => context
                              .read<DuelBloc>()
                              .add(const DuelCreateRequested())
                          : null,
                      icon: const Icon(Icons.sports_kabaddi),
                      label: const Text('Найти соперника'),
                    ),
                    if (stats.attack == 0)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Text('Сначала выкуй и надень оружие.',
                            style: TextStyle(color: ForgePalette.warning)),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HpColumn extends StatelessWidget {
  const _HpColumn({
    required this.label,
    required this.hp,
    required this.max,
    required this.color,
  });

  final String label;
  final int hp;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final frac = max == 0 ? 0.0 : hp / max;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleSmall),
            Text('$hp/$max', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 4),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: null, end: frac),
          duration: const Duration(milliseconds: 300),
          builder: (context, v, _) => ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: v,
              minHeight: 10,
              backgroundColor: ForgePalette.surfaceHigh,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
      ],
    );
  }
}

class _ZoneChips extends StatelessWidget {
  const _ZoneChips({
    required this.selected,
    required this.armor,
    required this.enabled,
    required this.onSelected,
  });

  final String selected;
  final Map<String, int> armor;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final zone in battleZones)
          ChoiceChip(
            label: Text('${zoneLabels[zone]} · ${armor[zone] ?? 0}'),
            selected: selected == zone,
            onSelected: enabled ? (_) => onSelected(zone) : null,
          ),
      ],
    );
  }
}