import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/db/save_repository.dart';
import '../../domain/models/forged_item.dart';
import '../../domain/models/game_content.dart';
import '../../domain/models/player_progress.dart';
import 'character_bloc.dart';

class CharacterScreen extends StatelessWidget {
  const CharacterScreen({
    super.key,
    this.repository,
    this.initialProgress,
    this.initialItems,
  });

  final SaveRepository? repository;
  final PlayerProgress? initialProgress;
  final List<ForgedItem>? initialItems;

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    return BlocProvider(
      create: (_) => CharacterBloc(
        content: content,
        repository: repository,
        initialProgress: initialProgress,
        initialItems: initialItems,
      ),
      child: const _CharacterView(),
    );
  }
}

class _CharacterView extends StatelessWidget {
  const _CharacterView();

  static const _slots = [
    ('head', 'Шлем', Icons.shield),
    ('torso', 'Нагрудник', Icons.shield_outlined),
    ('arms', 'Перчатки', Icons.back_hand),
    ('legs', 'Сапоги', Icons.directions_run),
    ('weapon', 'Оружие', Icons.gavel),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Персонаж')),
      body: BlocBuilder<CharacterBloc, CharacterState>(
        builder: (context, state) {
          final bloc = context.read<CharacterBloc>();
          final content = bloc.content;
          final stats = state.stats;
          final equipped = state.equippedBySlot;

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Уровень ${state.progress.level}',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text('Атака: ${stats.attack}'),
                      Text('Защита: ${stats.defense.entries.map((e) => '${e.key}: ${e.value}').join(', ')}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Экипировка', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              for (final slot in _slots)
                _SlotTile(
                  slotId: slot.$1,
                  slotName: slot.$2,
                  icon: slot.$3,
                  item: equipped[slot.$1],
                  content: content,
                  onEquip: () => _showEquipModal(context, bloc, state, slot.$1),
                  onUnequip: () => bloc.add(UnequipItem(slot.$1)),
                ),
              const SizedBox(height: 16),
              Text('Инвентарь (${state.items.length})',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              if (state.items.isEmpty) const Text('Пусто'),
              for (final item in state.items.where((i) => i.equippedSlot == null))
                ListTile(
                  dense: true,
                  leading: CircleAvatar(radius: 10, backgroundColor: Color(item.colorArgb)),
                  title: Text(content.recipesById[item.recipeId]?.name ?? '?'),
                  subtitle: Text(content.oresById[item.primaryOreId]?.name ?? ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: () {
                      final recipe = content.recipesById[item.recipeId];
                      if (recipe != null) {
                        bloc.add(EquipItem(item.id, recipe.slot));
                      }
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showEquipModal(BuildContext context, CharacterBloc bloc, CharacterState state, String slotId) {
    final content = bloc.content;
    final available = state.items.where((i) {
      final recipe = content.recipesById[i.recipeId];
      return recipe?.slot == slotId && i.equippedSlot == null;
    }).toList();

    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView(
        children: [
          const ListTile(title: Text('Выберите предмет')),
          for (final item in available)
            ListTile(
              leading: CircleAvatar(radius: 10, backgroundColor: Color(item.colorArgb)),
              title: Text(content.recipesById[item.recipeId]?.name ?? '?'),
              onTap: () {
                bloc.add(EquipItem(item.id, slotId));
                Navigator.pop(ctx);
              },
            ),
          if (available.isEmpty) const ListTile(title: Text('Нет доступных предметов')),
        ],
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.slotId,
    required this.slotName,
    required this.icon,
    required this.item,
    required this.content,
    required this.onEquip,
    required this.onUnequip,
  });

  final String slotId;
  final String slotName;
  final IconData icon;
  final ForgedItem? item;
  final GameContent content;
  final VoidCallback onEquip;
  final VoidCallback onUnequip;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(slotName),
        subtitle: item != null
            ? Text('${content.recipesById[item!.recipeId]?.name} (${content.oresById[item!.primaryOreId]?.name})')
            : const Text('Пусто'),
        trailing: item != null
            ? IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: onUnequip)
            : IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: onEquip),
      ),
    );
  }
}