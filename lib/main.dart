import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/app/app_bloc.dart';
import 'core/content/content_loader.dart';
import 'data/db/app_database.dart';
import 'data/db/save_repository.dart';
import 'domain/models/game_content.dart';
import 'features/home_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await ContentLoader.load();
  final repository = SaveRepository(await openDatabase());

  final saved = await repository.load();
  final items = await repository.loadItems();
  final restored = saved?.regenerateStamina(
    DateTime.now(),
    max: content.config.staminaMax,
    regenSeconds: content.config.staminaRegenSeconds,
  );

  runApp(OreForgeApp(
    content: content,
    repository: repository,
    initialProgress: restored,
    initialItems: items,
  ));
}

class OreForgeApp extends StatelessWidget {
  const OreForgeApp({
    super.key,
    required this.content,
    this.repository,
    this.initialProgress,
    this.initialItems,
  });

  final GameContent content;
  final SaveRepository? repository;
  final dynamic initialProgress;
  final dynamic initialItems;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ore Forge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: content),
          RepositoryProvider.value(value: repository),
        ],
        child: BlocProvider(
          create: (_) => AppBloc(
            content: content,
            repository: repository,
          )..add(AppLoaded(
              progress: initialProgress ?? _defaultProgress(content),
              items: initialItems ?? const [],
            )),
          child: const HomeShell(),
        ),
      ),
    );
  }

  static dynamic _defaultProgress(GameContent content) {
    // Импорт PlayerProgress здесь не нужен — передаём через AppLoaded
    return null;
  }
}