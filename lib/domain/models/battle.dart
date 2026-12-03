import 'package:equatable/equatable.dart';

const battleZones = ['head', 'torso', 'arms', 'legs'];

const zoneLabels = {
  'head': 'Голова',
  'torso': 'Корпус',
  'arms': 'Руки',
  'legs': 'Ноги',
};

const zoneIcons = {
  'head': '🛡',
  'torso': '🎽',
  'arms': '🧤',
  'legs': '🥾',
};

class TurnAction extends Equatable {
  const TurnAction({required this.attackZone, required this.blockZone});

  final String attackZone;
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
    this.playerDealt = 0,
    this.botDealt = 0,
    this.playerBlocked = false,
    this.botBlocked = false,
    this.playerCrit = false,
    this.botCrit = false,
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
  final int playerDealt;
  final int botDealt;
  final bool playerBlocked;
  final bool botBlocked;
  final bool playerCrit;
  final bool botCrit;

  bool get isPlayerAlive => playerHp > 0;
  bool get isBotAlive => botHp > 0;
  bool get isFinished => !isPlayerAlive || !isBotAlive;

  BattleState copyWith({
    int? playerHp,
    int? botHp,
    int? turn,
    List<String>? log,
    int? playerDealt,
    int? botDealt,
    bool? playerBlocked,
    bool? botBlocked,
    bool? playerCrit,
    bool? botCrit,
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
        playerDealt: playerDealt ?? this.playerDealt,
        botDealt: botDealt ?? this.botDealt,
        playerBlocked: playerBlocked ?? this.playerBlocked,
        botBlocked: botBlocked ?? this.botBlocked,
        playerCrit: playerCrit ?? this.playerCrit,
        botCrit: botCrit ?? this.botCrit,
      );

  @override
  List<Object?> get props => [
        playerHp, botHp, playerMaxHp, botMaxHp, turn, log,
        playerDefenseByZone, botDefenseByZone, playerAttack, botAttack,
        playerDealt, botDealt, playerBlocked, botBlocked, playerCrit, botCrit,
      ];
}

class BattleOutcome extends Equatable {
  const BattleOutcome({
    required this.playerWon,
    required this.xpGained,
    required this.turns,
  });

  final bool playerWon;
  final int xpGained;
  final int turns;

  @override
  List<Object?> get props => [playerWon, xpGained, turns];
}