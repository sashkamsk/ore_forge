import 'package:flutter/material.dart';
import 'battle/battle_screen.dart';
import '../data/db/save_repository.dart';
import '../domain/models/forged_item.dart';
import '../domain/models/game_content.dart';
import '../domain/models/player_progress.dart';
import 'character/character_screen.dart';
import 'forge/forge_screen.dart';
import 'mine/mine_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.content, this.repository});

  final GameContent content;
  final SaveRepository? repository;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  PlayerProgress? _progress;
  List<ForgedItem>? _items;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final repo = widget.repository;
    PlayerProgress? progress;
    List<ForgedItem>? items;
    if (repo != null) {
      progress = await repo.load();
      items = await repo.loadItems();
      progress = progress?.regenerateStamina(
        DateTime.now(),
        max: widget.content.config.staminaMax,
        regenSeconds: widget.content.config.staminaRegenSeconds,
      );
    }
    progress ??= PlayerProgress.initial(
      now: DateTime.now(),
      rngSeed: 20261201,
      staminaMax: widget.content.config.staminaMax,
    );
    items ??= const [];
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _items = items;
      _loading = false;
    });
  }

  void _switch(int index) {
    setState(() => _index = index);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _progress == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          MineScreen(repository: widget.repository, initialProgress: _progress),
          ForgeScreen(repository: widget.repository, initialProgress: _progress),
          BattleScreen(initialProgress: _progress),
          CharacterScreen(
            repository: widget.repository,
            initialProgress: _progress,
            initialItems: _items,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _switch,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.gavel), label: 'Бой'),
          NavigationDestination(icon: Icon(Icons.landscape), label: 'Шахта'),
          NavigationDestination(icon: Icon(Icons.hardware), label: 'Кузня'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Персонаж'),
        ],
      ),
    );
  }
}