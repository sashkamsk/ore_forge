import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/core/content/content_loader.dart';
import 'package:ore_forge/domain/models/game_content.dart';
import 'package:ore_forge/domain/services/forging_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameContent content;

  setUpAll(() async {
    content = await ContentLoader.load();
  });

  Ore ore(String id) => content.oresById[id]!;
  Recipe recipe(String id) => content.recipesById[id]!;

  test('шанс падает с тиром и растёт с навыком', () {
    final engine = ForgingEngine(content: content);
    final r = recipe('sword');
    final lowTier = engine.successChance(
        recipe: r, primary: ore('copper'), forgingSkill: 0);
    final highTier = engine.successChance(
        recipe: r, primary: ore('valorite'), forgingSkill: 0);
    final skilled = engine.successChance(
        recipe: r, primary: ore('valorite'), forgingSkill: 100);

    expect(highTier, lessThan(lowTier));
    expect(skilled, greaterThan(highTier));
  });

  test('шанс ограничен сверху и снизу', () {
    final engine = ForgingEngine(content: content);
    final maxed = engine.successChance(
        recipe: recipe('fork'), primary: ore('copper'), forgingSkill: 1000);
    final minned = engine.successChance(
        recipe: recipe('body'), primary: ore('valorite'), forgingSkill: 0);

    expect(maxed, lessThanOrEqualTo(0.99));
    expect(minned, greaterThanOrEqualTo(0.05));
  });

  test('детерминирован при одинаковом seed', () {
    final a = ForgingEngine(content: content, random: Random(11));
    final b = ForgingEngine(content: content, random: Random(11));

    for (var i = 0; i < 30; i++) {
      final oa = a.forge(
          recipe: recipe('sword'), primary: ore('iron'), forgingSkill: 20);
      final ob = b.forge(
          recipe: recipe('sword'), primary: ore('iron'), forgingSkill: 20);
      expect(oa.success, ob.success);
      expect(oa.qualityRoll, ob.qualityRoll);
    }
  });

  test('провал возвращает часть руды', () {
    final engine = ForgingEngine(content: content, random: Random(3));
    ForgingOutcome? fail;
    for (var i = 0; i < 200 && fail == null; i++) {
      final o = engine.forge(
          recipe: recipe('sword'), primary: ore('valorite'), forgingSkill: 0);
      if (!o.success) fail = o;
    }

    expect(fail, isNotNull);
    expect(fail!.refundOreQty, (3 * content.config.refundOnFail).floor());
    expect(fail.xpGained, recipe('sword').xpOnFail);
  });

  test('успех не возвращает руду', () {
    final engine = ForgingEngine(content: content, random: Random(4));
    ForgingOutcome? ok;
    for (var i = 0; i < 200 && ok == null; i++) {
      final o = engine.forge(
          recipe: recipe('fork'), primary: ore('copper'), forgingSkill: 50);
      if (o.success) ok = o;
    }

    expect(ok, isNotNull);
    expect(ok!.refundOreQty, 0);
    expect(ok.xpGained, recipe('fork').xpOnSuccess);
  });

  test('частота успехов близка к расчётному шансу', () {
    final engine = ForgingEngine(content: content, random: Random(77));
    final chance = engine.successChance(
        recipe: recipe('sword'), primary: ore('iron'), forgingSkill: 30);

    const n = 5000;
    var wins = 0;
    for (var i = 0; i < n; i++) {
      final o = engine.forge(
          recipe: recipe('sword'), primary: ore('iron'), forgingSkill: 30);
      if (o.success) wins++;
    }

    expect(wins / n, closeTo(chance, 0.03));
  });

  test('смешивание цвета корректно на краях и симметрично', () {
    final primary = ore('copper').color;
    final imp = ore('silver').color;

    expect(mixOreColors(primary, imp, 0), primary);
    expect(mixOreColors(primary, imp, 1), imp);
    expect(mixOreColors(primary, imp, 0.5), mixOreColors(imp, primary, 0.5));
  });

  test('без примеси цвет изделия равен цвету основной руды', () {
    final engine = ForgingEngine(content: content, random: Random(5));
    final o = engine.forge(
        recipe: recipe('sword'), primary: ore('cobalt'), forgingSkill: 10);
    expect(o.itemColor, ore('cobalt').color);
  });
}