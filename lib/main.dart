import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/content/content_loader.dart';
import 'data/db/app_database.dart';
import 'data/db/save_repository.dart';
import 'domain/models/game_content.dart';
import 'features/home_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await ContentLoader.load();
  final repository = SaveRepository(await openDatabase());
  runApp(OreForgeApp(content: content, repository: repository));
}

class OreForgeApp extends StatelessWidget {
  const OreForgeApp({super.key, required this.content, this.repository});

  final GameContent content;
  final SaveRepository? repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ore Forge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: RepositoryProvider.value(
        value: content,
        child: HomeShell(content: content, repository: repository),
      ),
    );
  }
}