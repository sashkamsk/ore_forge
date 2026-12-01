import 'package:flutter/material.dart';
import 'package:ore_forge/core/content/content_loader.dart';
import 'package:ore_forge/domain/models/game_content.dart';

void main() {
  runApp(const OreForgeApp());
}

class OreForgeApp extends StatelessWidget {
  const OreForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ore Forge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const ContentScreen(),
    );
  }
}

class ContentScreen extends StatefulWidget {
  const ContentScreen({super.key});

  @override
  State<ContentScreen> createState() => _ContentScreenState();
}

class _ContentScreenState extends State<ContentScreen> {
  late final Future<GameContent> _content = ContentLoader.load();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ore Forge — контент')),
      body: FutureBuilder<GameContent>(
        future: _content,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Ошибка контента:\n${snapshot.error}',
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          }

          final content = snapshot.data;
          if (content == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Text('Руды (${content.ores.length})',
                  style: Theme.of(context).textTheme.titleMedium),
              for (final ore in content.ores) _OreTile(ore: ore),
              const SizedBox(height: 16),
              Text('Пещеры (${content.caves.length})',
                  style: Theme.of(context).textTheme.titleMedium),
              for (final cave in content.caves)
                ListTile(
                  dense: true,
                  title: Text(cave.name),
                  subtitle: Text(
                    'ур. ${cave.unlockLevel} · выносливость ${cave.staminaCost} · опыт ${cave.skillXp}',
                  ),
                  trailing: Text('Σ ${cave.totalWeight}'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _OreTile extends StatelessWidget {
  const _OreTile({required this.ore});

  final Ore ore;

  Color get _color =>
      Color(int.parse('FF${ore.colorHex.replaceFirst('#', '')}', radix: 16));

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: CircleAvatar(backgroundColor: _color, radius: 12),
      title: Text(ore.name),
      subtitle: Text(
        'тир ${ore.tier} · твёрдость ${ore.hardness} · навык ${ore.minSkill}',
      ),
      trailing: Text('w ${ore.weightBase}'),
    );
  }
}