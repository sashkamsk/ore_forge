import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:ore_forge/domain/models/game_content.dart';

class ContentLoader {
  const ContentLoader._();

  static Future<GameContent> load() async {
    final ores = await _readList('assets/content/ores.json', Ore.fromJson);
    final caves = await _readList('assets/content/caves.json', Cave.fromJson);
    final configRaw = await rootBundle.loadString('assets/content/config.json');

    final content = GameContent(
      ores: ores,
      caves: caves,
      config: GameConfig.fromJson(jsonDecode(configRaw) as Map<String, dynamic>),
    );

    _validate(content);
    return content;
  }

  static Future<List<T>> _readList<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final raw = jsonDecode(await rootBundle.loadString(path)) as List;
    return raw.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }

  static void _validate(GameContent content) {
    if (content.ores.isEmpty) {
      throw const FormatException('ores.json пуст');
    }
    for (final cave in content.caves) {
      if (cave.totalWeight <= 0) {
        throw FormatException('Пещера ${cave.id}: сумма весов должна быть > 0');
      }
      for (final drop in cave.drops) {
        if (!content.oresById.containsKey(drop.oreId)) {
          throw FormatException(
            'Пещера ${cave.id}: неизвестная руда "${drop.oreId}"',
          );
        }
      }
    }
  }
}