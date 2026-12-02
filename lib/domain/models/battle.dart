import 'package:equatable/equatable.dart';

class TurnAction extends Equatable {
  const TurnAction({
    required this.attackZone,
    required this.blockZone,
  });

  final String attackZone; // head, torso, arms, legs
  final String blockZone;

  @override
  List<Object?> get props => [attackZone, blockZone];
}

class BattleState extends Equatable {
  const BattleState({
    required this.playerHp,
    required this.botHp,
    required this.playerMaxHp,
    required this.botMaxHp,
    required this.turn,
    required this.log,
    required this.playerDefenseByZone,
    required this.botDefenseByZone,
    required this.playerAttack,
    required this.botAttack,
  });

  final int playerHp;
  final int botHp;
  final int playerMaxHp;
  final int botMaxHp;
  final int turn;
  final List<String> log;
  final Map<String, int> playerDefenseByZone;
  final Map<String, int> botDefenseByZone;
  final int playerAttack;
  final int botAttack;

  bool get isPlayerAlive => playerHp > 0;
  bool get isBotAlive => botHp > 0;
  bool get isFinished => !isPlayerAlive || !isBotAlive;

  BattleState copyWith({
    int? playerHp,
    int? botHp,
    int? turn,
    List<String>? log,
  }) =>
      BattleState(
        playerHp: playerHp ?? this.playerHp,
        botHp: botHp ?? this.botHp,
        playerMaxHp: playerMaxHp,
        botMaxHp: botMaxHp,
        turn: turn ?? this.turn,
        log: log ?? this.log,
        playerDefenseByZone: playerDefenseByZone,
        botDefenseByZone: botDefenseByZone,
        playerAttack: playerAttack,
        botAttack: botAttack,
      );

  @override
  List<Object?> get props => [
        playerHp, botHp, playerMaxHp, botMaxHp, turn, log,
        playerDefenseByZone, botDefenseByZone, playerAttack, botAttack,
      ];
}

class BattleOutcome {
  const BattleOutcome({
    required this.playerWon,
    required this.xpGained,
    required this.turns,
  });

  final bool playerWon;
  final int xpGained;
  final int turns;
}