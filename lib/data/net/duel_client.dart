import '../../domain/models/battle.dart';
import '../../domain/models/duel.dart';
import '../../domain/services/duel_server.dart';

abstract class DuelClient {
  Future<DuelState> create({
    required int playerAttack,
    required Map<String, int> playerDefense,
    required int seed,
    int level = 1,
    double difficulty = 1.0,
  });

  Future<DuelState> submit(String duelId, TurnAction action);

  Future<DuelState> get(String duelId);
}

class LocalDuelClient implements DuelClient {
  LocalDuelClient({DuelServer? server, DateTime Function()? clock})
      : _server = server ?? DuelServer(),
        _clock = clock ?? DateTime.now;

  final DuelServer _server;
  final DateTime Function() _clock;

  int get _now => _clock().millisecondsSinceEpoch;

  @override
  Future<DuelState> create({
    required int playerAttack,
    required Map<String, int> playerDefense,
    required int seed,
    int level = 1,
    double difficulty = 1.0,
  }) async =>
      _server.createDuel(
        playerAttack: playerAttack,
        playerDefense: playerDefense,
        seed: seed,
        nowMillis: _now,
        level: level,
        difficulty: difficulty,
      );

  @override
  Future<DuelState> submit(String duelId, TurnAction action) async =>
      _server.submitTurn(duelId, action, _now);

  @override
  Future<DuelState> get(String duelId) async => _server.getState(duelId, _now);
}