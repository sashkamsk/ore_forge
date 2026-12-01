class ForgedItem {
  const ForgedItem({
    required this.id,
    required this.recipeId,
    required this.primaryOreId,
    this.impurityOreId,
    required this.impurityShare,
    required this.qualityRoll,
    required this.colorArgb,
    required this.forgingSkill,
    required this.createdAt,
    this.equippedSlot,
  });

  final String id;
  final String recipeId;
  final String primaryOreId;
  final String? impurityOreId;
  final double impurityShare;
  final int qualityRoll;
  final int colorArgb;
  final int forgingSkill;
  final DateTime createdAt;
  final String? equippedSlot;
}