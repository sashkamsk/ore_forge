import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../data/db/save_repository.dart';
import '../../domain/models/battle.dart';
import '../../domain/models/game_content.dart';
import 'battle_bloc.dart';

class BattleScreen extends StatelessWidget {
  const BattleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    final appBloc = context.read<AppBloc>();
    final repository = context.read<SaveRepository>();
    return BlocProvider(
      create: (_) => BattleBloc(
        content: content,
        repository: repository,
        appBloc: appBloc,
      ),
      child: const _BattleView(),
    );
  }
}

class _BattleView extends StatefulWidget {
  const _BattleView();

  @override
  State<_BattleView> createState() => _BattleViewState();
}

class _BattleViewState extends State<_BattleView> {
  String _attackZone = 'torso';
  String _blockZone = 'head';
  bool _muted = false;

  void _feedback({required bool crit, required bool tookHit}) {
    if (_muted) return;
    if (crit) {
      HapticFeedback.heavyImpact();
    } else if (tookHit) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    SystemSound.play(SystemSoundType.click);
  }

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бой'),
        actions: [
          IconButton(
            tooltip: _muted ? 'Включить отдачу' : 'Выключить отдачу',
            icon: Icon(_muted ? Icons.volume_off : Icons.volume_up),
            onPressed: () => setState(() => _muted = !_muted),
          ),
        ],
      ),
      body: BlocBuilder<BattleBloc, BattleStateModel>(
        builder: (context, state) {
          final battle = state.battleState;
          if (battle == null) return _StartCard(muted: _muted);

          final arenaName =
              content.arenasById[state.arenaId]?.name ?? Arena.fallback.name;

          return Stack(
            children: [
              _Arena(
                battle: battle,
                arenaName: arenaName,
                attackZone: _attackZone,
                blockZone: _blockZone,
                onAttack: (z) => setState(() => _attackZone = z),
                onBlock: (z) => setState(() => _blockZone = z),
                muted: _muted,
                onFeedback: _feedback,
                finished: battle.isFinished,
                outcomeDismissed: state.outcome == null,
              ),
              if (state.outcome != null)
                _OutcomeOverlay(outcome: state.outcome!),
            ],
          );
        },
      ),
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({required this.muted});

  final bool muted;

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    final arenas = content.effectiveArenas;

    return BlocBuilder<BattleBloc, BattleStateModel>(
      builder: (context, battleState) {
        return BlocBuilder<AppBloc, AppState>(
          builder: (context, app) {
            final stats = app.stats;
            final hasWeapon = stats.attack > 0;
            final level = app.progress.level;
            final selected = content.arenasById[battleState.arenaId] ??
                arenas.first;
            final defenseText = stats.defense.entries
                .where((e) => e.value > 0)
                .map((e) => '${zoneLabels[e.key]} ${e.value}')
                .join(', ');

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('⚔', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 12),
                    Text('Арена',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      'Атака ${stats.attack} · Защита '
                      '${defenseText.isEmpty ? 'нет' : defenseText}',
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
                                    .read<BattleBloc>()
                                    .add(ArenaSelected(arena.id))
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Сила противника ×${selected.difficulty.toStringAsFixed(2)}'
                      ' · опыт +${selected.xpWin} за победу',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    if (!hasWeapon)
                      const Text(
                        'Сначала выкуй и надень оружие в кузне и у персонажа.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.amber),
                      ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<BattleBloc>().add(const BattleStarted()),
                      icon: const Icon(Icons.sports_kabaddi),
                      label: const Text('Начать бой'),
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

class _Arena extends StatelessWidget {
  const _Arena({
    required this.battle,
    required this.arenaName,
    required this.attackZone,
    required this.blockZone,
    required this.onAttack,
    required this.onBlock,
    required this.muted,
    required this.onFeedback,
    required this.finished,
    required this.outcomeDismissed,
  });

  final BattleState battle;
  final String arenaName;
  final String attackZone;
  final String blockZone;
  final ValueChanged<String> onAttack;
  final ValueChanged<String> onBlock;
  final bool muted;
  final void Function({required bool crit, required bool tookHit}) onFeedback;
  final bool finished;
  final bool outcomeDismissed;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<BattleBloc>();
    final shakeKey = ValueKey(battle.turn);

    return TweenAnimationBuilder<double>(
      key: shakeKey,
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      builder: (context, t, child) {
        final dx = math.sin(t * math.pi * 6) * (1 - t) * (battle.botDealt > 0 ? 6 : 2);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(arenaName, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _HpBar(
                  label: 'Вы',
                  hp: battle.playerHp,
                  max: battle.playerMaxHp,
                  color: Colors.lightGreenAccent,
                  floater: battle.botDealt > 0 ? '−${battle.botDealt}' : null,
                  floaterColor: Colors.redAccent,
                  turn: battle.turn,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HpBar(
                  label: 'Бот',
                  hp: battle.botHp,
                  max: battle.botMaxHp,
                  color: Colors.redAccent,
                  floater: battle.playerDealt > 0 ? '−${battle.playerDealt}' : null,
                  floaterColor: Colors.amberAccent,
                  turn: battle.turn,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Атаковать', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          _ZoneGrid(
            selected: attackZone,
            armor: battle.botDefenseByZone,
            armorLabel: 'броня бота',
            enabled: !finished,
            onSelected: onAttack,
          ),
          const SizedBox(height: 12),
          Text('Блокировать', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          _ZoneGrid(
            selected: blockZone,
            armor: battle.playerDefenseByZone,
            armorLabel: 'ваша броня',
            enabled: !finished,
            onSelected: onBlock,
          ),
          const SizedBox(height: 16),
          if (!finished)
            FilledButton.icon(
              onPressed: () {
                bloc.add(TurnSubmitted(
                  TurnAction(attackZone: attackZone, blockZone: blockZone),
                ));
                onFeedback(crit: battle.playerCrit, tookHit: battle.botDealt > 0);
              },
              icon: const Icon(Icons.flash_on),
              label: const Text('Ход'),
            )
          else
            Column(
              children: [
                Text(
                  battle.isPlayerAlive ? 'Бот повержен' : 'Вы пали',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => bloc.add(const BattleRestarted()),
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Новый бой'),
                ),
              ],
            ),
          const SizedBox(height: 16),
          Text('Лог', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          if (battle.log.isEmpty) const Text('Выбери зоны и сделай ход.'),
          for (final entry in battle.log)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(entry, style: Theme.of(context).textTheme.bodySmall),
            ),
        ],
      ),
    );
  }
}

class _HpBar extends StatelessWidget {
  const _HpBar({
    required this.label,
    required this.hp,
    required this.max,
    required this.color,
    required this.floater,
    required this.floaterColor,
    required this.turn,
  });

  final String label;
  final int hp;
  final int max;
  final Color color;
  final String? floater;
  final Color floaterColor;
  final int turn;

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
            SizedBox(
              height: 20,
              child: floater == null
                  ? const SizedBox.shrink()
                  : TweenAnimationBuilder<double>(
                      key: ValueKey('$turn-$floater'),
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 600),
                      builder: (context, t, child) => Opacity(
                        opacity: (1 - t).clamp(0, 1),
                        child: Transform.translate(
                          offset: Offset(0, -14 * t),
                          child: child,
                        ),
                      ),
                      child: Text(
                        floater!,
                        style: TextStyle(
                          color: floaterColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ),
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
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('$hp / $max', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _ZoneGrid extends StatelessWidget {
  const _ZoneGrid({
    required this.selected,
    required this.armor,
    required this.armorLabel,
    required this.enabled,
    required this.onSelected,
  });

  final String selected;
  final Map<String, int> armor;
  final String armorLabel;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      childAspectRatio: 0.85,
      children: [
        for (final zone in battleZones)
          InkWell(
            onTap: enabled ? () => onSelected(zone) : null,
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: selected == zone
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Colors.white10,
                border: Border.all(
                  color: selected == zone
                      ? Theme.of(context).colorScheme.primary
                      : Colors.white24,
                  width: selected == zone ? 2 : 1,
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(zoneIcons[zone]!, style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 2),
                  Text(
                    zoneLabels[zone]!,
                    style: Theme.of(context).textTheme.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    '${armor[zone] ?? 0}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.amberAccent,
                        ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _OutcomeOverlay extends StatelessWidget {
  const _OutcomeOverlay({required this.outcome});

  final BattleOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<BattleBloc>();
    return Container(
      color: Colors.black87,
      alignment: Alignment.center,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutBack,
        builder: (context, t, child) => Transform.scale(
          scale: 0.8 + 0.2 * t,
          child: Opacity(opacity: t.clamp(0, 1), child: child),
        ),
        child: Card(
          margin: const EdgeInsets.all(32),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  outcome.playerWon ? '🏆' : '💀',
                  style: const TextStyle(fontSize: 56),
                ),
                const SizedBox(height: 8),
                Text(
                  outcome.playerWon ? 'Победа!' : 'Поражение',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text('Опыт +${outcome.xpGained} · Ходов ${outcome.turns}'),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => bloc.add(const BattleRestarted()),
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Новый бой'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => bloc.add(const BattleOutcomeDismissed()),
                  child: const Text('Посмотреть лог'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}