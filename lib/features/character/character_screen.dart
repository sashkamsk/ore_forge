import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../core/theme/forge_theme.dart';
import '../../data/db/save_repository.dart';
import '../../domain/models/battle.dart';
import '../../domain/models/forged_item.dart';
import '../../domain/models/game_content.dart';
import 'character_bloc.dart';

class CharacterScreen extends StatelessWidget {
  const CharacterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final content = context.read<GameContent>();
    final appState = context.read<AppBloc>().state;
    final repository = context.read<SaveRepository>();
    final appBloc = context.read<AppBloc>();
    return BlocProvider(
      create: (_) => CharacterBloc(
        content: content,
        repository: repository,
        appBloc: appBloc,
        initialProgress: appState.progress,
        initialItems: appState.items,
      ),
      child: BlocListener<AppBloc, AppState>(
        listener: (context, app) {
          final character = context.read<CharacterBloc>();
          if (app.progress != character.state.progress ||
              app.items != character.state.items) {
            character.add(CharacterSynced(progress: app.progress, items: app.items));
          }
        },
        child: const _CharacterView(),
      ),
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
          final unequipped =
              state.items.where((i) => i.equippedSlot == null).toList();

          return Scrollbar(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('⛏', style: TextStyle(fontSize: 26)),
                            const SizedBox(width: 10),
                            Text('Уровень ${state.progress.level}',
                                style: Theme.of(context).textTheme.titleMedium),
                            const Spacer(),
                            Text('опыт ${state.progress.xp}',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _StatChip(
                              label: 'Атака',
                              value: stats.attack,
                              color: ForgePalette.molten,
                            ),
                            for (final zone in battleZones)
                              if ((stats.defense[zone] ?? 0) > 0)
                                _StatChip(
                                  label: zoneLabels[zone]!,
                                  value: stats.defense[zone]!,
                                  color: ForgePalette.info,
                                ),
                            if (stats.defense.values.every((v) => v == 0))
                              const _StatChip(
                                label: 'Защита',
                                value: 0,
                                color: ForgePalette.textLow,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Экипировка', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                for (final slot in _slots)
                  _SlotTile(
                    slotName: slot.$2,
                    icon: slot.$3,
                    item: equipped[slot.$1],
                    content: content,
                    onEquip: () => _showEquipModal(context, bloc, state, slot.$1),
                    onUnequip: () => bloc.add(UnequipItem(slot.$1)),
                  ),
                const SizedBox(height: 16),
                Text('Инвентарь (${unequipped.length})',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                if (unequipped.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Пусто — выкуй предметы в кузне.'),
                  ),
                for (final item in unequipped)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 12,
                        backgroundColor: Color(item.colorArgb),
                      ),
                      title: Text(content.recipesById[item.recipeId]?.name ?? '?'),
                      subtitle: Text(content.oresById[item.primaryOreId]?.name ?? ''),
                      trailing: IconButton(
                        tooltip: 'Экипировать',
                        icon: const Icon(Icons.arrow_upward,
                            color: ForgePalette.ember),
                        onPressed: () {
                          final recipe = content.recipesById[item.recipeId];
                          if (recipe != null) {
                            bloc.add(EquipItem(item.id, recipe.slot));
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showEquipModal(BuildContext context, CharacterBloc bloc, CharacterState state,
      String slotId) {
    final content = bloc.content;
    final available = state.items.where((i) {
      final recipe = content.recipesById[i.recipeId];
      return recipe?.slot == slotId && i.equippedSlot == null;
    }).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: ForgePalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(8),
          children: [
            ListTile(
              title: Text('Выберите предмет',
                  style: Theme.of(context).textTheme.titleSmall),
            ),
            for (final item in available)
              ListTile(
                leading: CircleAvatar(
                    radius: 12, backgroundColor: Color(item.colorArgb)),
                title: Text(content.recipesById[item.recipeId]?.name ?? '?'),
                subtitle: Text(content.oresById[item.primaryOreId]?.name ?? ''),
                onTap: () {
                  bloc.add(EquipItem(item.id, slotId));
                  Navigator.pop(ctx);
                },
              ),
            if (available.isEmpty)
              const ListTile(title: Text('Нет доступных предметов')),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ForgePalette.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(width: 8),
          Text('$value',
              style: TextStyle(color: color, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.slotName,
    required this.icon,
    required this.item,
    required this.content,
    required this.onEquip,
    required this.onUnequip,
  });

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
        leading: Icon(icon,
            color: item != null ? ForgePalette.ember : ForgePalette.textLow),
        title: Text(slotName),
        subtitle: item != null
            ? Text('${content.recipesById[item!.recipeId]?.name} '
                '(${content.oresById[item!.primaryOreId]?.name})')
            : const Text('Пусто'),
        trailing: item != null
            ? IconButton(
                tooltip: 'Снять',
                icon: const Icon(Icons.remove_circle_outline,
                    color: ForgePalette.danger),
                onPressed: onUnequip)
            : IconButton(
                tooltip: 'Экипировать',
                icon: const Icon(Icons.add_circle_outline,
                    color: ForgePalette.ember),
                onPressed: onEquip),
      ),
    );
  }
}