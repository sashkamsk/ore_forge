import 'package:flutter_test/flutter_test.dart';
import 'package:ore_forge/core/content/content_loader.dart';
import 'package:ore_forge/features/mine/mining_bloc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('MinePressed списывает выносливость и добавляет запись в лог', () async {
    final content = await ContentLoader.load();
    final bloc = MiningBloc(
      content: content,
      clock: () => DateTime(2026, 12, 1, 12, 0, 0),
      rngSeed: 5,
    );
    addTearDown(bloc.close);

    final states = <MiningState>[];
    final subscription = bloc.stream.listen(states.add);
    addTearDown(subscription.cancel);

    bloc.add(const MinePressed());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(states, isNotEmpty);
    expect(states.last.progress.stamina, 95);
    expect(states.last.log, hasLength(1));
  });

  test('без выносливости состояние не меняется', () async {
    final content = await ContentLoader.load();
    final bloc = MiningBloc(
      content: content,
      clock: () => DateTime(2026, 12, 1, 12, 0, 0),
      rngSeed: 5,
    );
    addTearDown(bloc.close);

    // Имитируем пустую выносливость через 20 нажатий по 5.
    for (var i = 0; i < 20; i++) {
      bloc.add(const MinePressed());
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(bloc.state.progress.stamina, 0);

    final before = bloc.state;
    bloc.add(const MinePressed());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state, same(before));
  });
}