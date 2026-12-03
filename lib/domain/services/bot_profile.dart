/// Масштабирование противника под уровень игрока.
/// Единая точка настройки сложности боя.
class BotProfile {
  const BotProfile({
    required this.hp,
    required this.attack,
    required this.defenseByZone,
  });

  final int hp;
  final int attack;
  final Map<String, int> defenseByZone;

  /// [difficulty] — множитель для будущих уровней арены (1.0 — обычный бой).
  factory BotProfile.forLevel(int level, {double difficulty = 1.0}) {
    final l = level < 1 ? 1 : level;
    final d = difficulty <= 0 ? 1.0 : difficulty;
    return BotProfile(
      hp: ((40 + 6 * l) * d).round(),
      attack: ((6 + 2.2 * l) * d).round(),
      defenseByZone: {
        'head': ((3 + 0.15 * l) * d).round(),
        'torso': ((4 + 0.20 * l) * d).round(),
        'arms': ((2 + 0.12 * l) * d).round(),
        'legs': ((2 + 0.12 * l) * d).round(),
      },
    );
  }
}