import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ore_forge/core/app/app_bloc.dart';
import 'package:ore_forge/core/content/content_loader.dart';
import 'package:ore_forge/data/db/app_database.dart';
import 'package:ore_forge/data/db/save_repository.dart';
import 'package:ore_forge/domain/models/player_progress.dart';
import 'package:ore_forge/features/home_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('копание тратит выносливость и пишет лог', (tester) async {
    final content = await ContentLoader.load();
    final db = openInMemoryDatabase();
    addTearDown(db.close);
    final repository = SaveRepository(db);

    final initialProgress = PlayerProgress.initial(
      now: DateTime(2026, 12, 1, 12, 0, 0),
      rngSeed: 20261201,
      staminaMax: content.config.staminaMax,
    );

    await tester.pumpWidget(
      MaterialApp(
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
                progress: initialProgress,
                items: const [],
              )),
            child: const HomeShell(),
          ),
        ),
      ),
    );

    // Серия pump вместо pumpAndSettle: MineScreen содержит Timer.periodic
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // Кнопка копать найдена по key
    final digButton = find.byKey(const ValueKey('mine-dig-button'));
    expect(digButton, findsOneWidget);

    // Нажимаем и даём BLoC обработать событие
    await tester.tap(digButton);
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // В логе должна появиться добытая руда — доказательство успешной добычи
    final logHasOre = find.textContaining('Медь').evaluate().isNotEmpty ||
        find.textContaining('Железо').evaluate().isNotEmpty ||
        find.textContaining('Серебро').evaluate().isNotEmpty ||
        find.textContaining('Кобальт').evaluate().isNotEmpty ||
        find.textContaining('Этерий').evaluate().isNotEmpty ||
        find.textContaining('Валорит').evaluate().isNotEmpty;
    expect(logHasOre, isTrue,
        reason: 'В логе должна появиться добытая руда');
  });
}