import 'package:equatable/equatable.dart';

enum DuelStatus { active, finished }

class DuelState extends Equatable {
  const DuelState({
    required this.id,
    required this.turn,
    required this.playerHp,
    required this.oppHp,
    required this.maxHp,
    required this.deadlineAtMillis,
    required this.log,
    required this.status,
    required this.playerAttack,
    required this.oppAttack,
    required this.playerDefense,
    required this.oppDefense,
    this.playerWon,
  });

  final String id;
  final int turn;
  final int playerHp;
  final int oppHp;
  final int maxHp;
  final int deadlineAtMillis;
  final List<String> log;
  final DuelStatus status;
  final int playerAttack;
  final int oppAttack;
  final Map<String, int> playerDefense;
  final Map<String, int> oppDefense;
  final bool? playerWon;

  bool get isFinished => status == DuelStatus.finished;

  DuelState copyWith({
    int? turn,
    int? playerHp,
    int? oppHp,
    int? deadlineAtMillis,
    List<String>? log,
    DuelStatus? status,
    bool? playerWon,
  }) =>
      DuelState(
        id: id,
        turn: turn ?? this.turn,
        playerHp: playerHp ?? this.playerHp,
        oppHp: oppHp ?? this.oppHp,
        maxHp: maxHp,
        deadlineAtMillis: deadlineAtMillis ?? this.deadlineAtMillis,
        log: log ?? this.log,
        status: status ?? this.status,
        playerAttack: playerAttack,
        oppAttack: oppAttack,
        playerDefense: playerDefense,
        oppDefense: oppDefense,
        playerWon: playerWon ?? this.playerWon,
      );

  @override
  List<Object?> get props => [
        id, turn, playerHp, oppHp, maxHp, deadlineAtMillis, log, status,
        playerAttack, oppAttack, playerDefense, oppDefense, playerWon,
      ];
}