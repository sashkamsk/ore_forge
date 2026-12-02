import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/battle.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';
import 'battle_bloc.dart';

class BattleScreen extends StatelessWidget {
  const BattleScreen({super.key, this.initialProgress});

  final PlayerProgress? initialProgress;

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    return BlocProvider(
      create: (_) => BattleBloc(
        content: content,
        initialProgress: initialProgress,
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
  String _selectedAttack = 'head';
  String _selectedBlock = 'torso';

  static const _zones = ['head', 'torso', 'arms', 'legs'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Бой')),
      body: BlocBuilder<BattleBloc, BattleStateModel>(
        builder: (context, state) {
          final bloc = context.read<BattleBloc>();
          final battle = state.battleState;

          if (battle == null) {
            return Center(
              child: ElevatedButton(
                onPressed: () {
                  bloc.add(const BattleStarted(
                    playerAttack: 10,
                    playerDefenseByZone: {
                      'head': 2, 'torso': 4, 'arms': 2, 'legs': 2,
                    },
                  ));
                },
                child: const Text('Начать бой'),
              ),
            );
          }

          if (state.outcome != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.outcome!.playerWon ? 'Победа!' : 'Поражение',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  Text('Опыт: +${state.outcome!.xpGained}'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Вернуться'),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(children: [
                    const Text('Вы'),
                    Text('${battle.playerHp}/${battle.playerMaxHp}'),
                  ]),
                  Column(children: [
                    const Text('Бот'),
                    Text('${battle.botHp}/${battle.botMaxHp}'),
                  ]),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Выберите действие'),
              const SizedBox(height: 8),
              DropdownButton<String>(
                value: _selectedAttack,
                items: _zones
                    .map((z) => DropdownMenuItem(value: z, child: Text(z)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedAttack = v!),
              ),
              DropdownButton<String>(
                value: _selectedBlock,
                items: _zones
                    .map((z) => DropdownMenuItem(value: z, child: Text(z)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedBlock = v!),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  bloc.add(TurnSubmitted(
                    TurnAction(
                      attackZone: _selectedAttack,
                      blockZone: _selectedBlock,
                    ),
                  ));
                  final updated = bloc.state.battleState;
                  if (updated != null && updated.isFinished) {
                    bloc.add(const BattleFinished());
                  }
                },
                child: const Text('Ход'),
              ),
              const SizedBox(height: 16),
              const Text('Лог'),
              for (final entry in battle.log) Text(entry),
            ],
          );
        },
      ),
    );
  }
}