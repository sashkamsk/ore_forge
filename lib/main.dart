import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/content/content_loader.dart';
import 'data/db/app_database.dart';
import 'data/db/save_repository.dart';
import 'domain/models/game_content.dart';
import 'domain/models/player_progress.dart';
import 'features/mine/mine_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await ContentLoader.load();
  final repository = SaveRepository(await openDatabase());

  final saved = await repository.load();
  final restored = saved?.regenerateStamina(
    DateTime.now(),
    max: content.config.staminaMax,
    regenSeconds: content.config.staminaRegenSeconds,
  );

  runApp(OreForgeApp(
    content: content,
    repository: repository,
    initialProgress: restored,
  ));
}

class OreForgeApp extends StatelessWidget {
  const OreForgeApp({
    super.key,
    required this.content,
    this.repository,
    this.initialProgress,
  });

  final GameContent content;
  final SaveRepository? repository;
  final PlayerProgress? initialProgress;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ore Forge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: RepositoryProvider.value(
        value: content,
        child: MineScreen(
          repository: repository,
          initialProgress: initialProgress,
        ),
      ),
    );
  }
}