import '../../domain/models/duel.dart';
import 'duel_server.dart';

abstract class DuelClient {
  Future<DuelState> create({
    required int playerAttack,
    required Map<String, int> playerDefense,
    required int seed,
    required int nowMillis,
    double difficulty = 1.0,
  });

  Future<DuelState> submit({
    required String duelId,
    required String playerAttackZone,
    required String playerBlockZone,
    required int nowMillis,
  });

  Future<DuelState> getState({
    required String duelId,
    required int nowMillis,
  });
}

class LocalDuelClient implements DuelClient {
  final DuelServer _server;

  LocalDuelClient({DuelServer? server}) : _server = server ?? DuelServer();

  @override
  Future<DuelState> create({
    required int playerAttack,
    required Map<String, int> playerDefense,
    required int seed,
    required int nowMillis,
    double difficulty = 1.0,
  }) {
    return _server.createDuel(
      playerAttack: playerAttack,
      playerDefense: playerDefense,
      seed: seed,
      nowMillis: nowMillis,
      difficulty: difficulty,
    );
  }

  @override
  Future<DuelState> submit({
    required String duelId,
    required String playerAttackZone,
    required String playerBlockZone,
    required int nowMillis,
  }) {
    return _server.submitTurn(
      duelId: duelId,
      playerAttackZone: playerAttackZone,
      playerBlockZone: playerBlockZone,
      nowMillis: nowMillis,
    );
  }

  @override
  Future<DuelState> getState({
    required String duelId,
    required int nowMillis,
  }) {
    return _server.getDuelState(
      duelId: duelId,
      nowMillis: nowMillis,
    );
  }
}