import 'package:flutter/material.dart';

import 'battle/battle_screen.dart';
import 'character/character_screen.dart';
import 'duel/duel_screen.dart';
import 'forge/forge_screen.dart';
import 'mine/mine_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _switch(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          MineScreen(),
          ForgeScreen(),
          CharacterScreen(),
          BattleScreen(),
          DuelScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _switch,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.landscape), label: 'Шахта'),
          NavigationDestination(icon: Icon(Icons.hardware), label: 'Кузня'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Персонаж'),
          NavigationDestination(icon: Icon(Icons.gavel), label: 'Бой'),
          NavigationDestination(icon: Icon(Icons.sports_kabaddi), label: 'Дуэли'),
        ],
      ),
    );
  }
}