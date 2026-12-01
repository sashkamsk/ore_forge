import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/content/content_loader.dart';
import 'domain/models/game_content.dart';
import 'features/mine/mine_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await ContentLoader.load();
  runApp(OreForgeApp(content: content));
}

class OreForgeApp extends StatelessWidget {
  const OreForgeApp({super.key, required this.content});

  final GameContent content;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ore Forge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: RepositoryProvider.value(
        value: content,
        child: const MineScreen(),
      ),
    );
  }
}