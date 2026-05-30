class ImpactScoreModel {
  const ImpactScoreModel({
    required this.donatedItems,
    required this.completedDeliveries,
    required this.ongsSupported,
  });

  final int donatedItems;
  final int completedDeliveries;
  final int ongsSupported;

  // Impact Score = (itens doados × 10) + (entregas concluídas × 20) + (ONGs × 5)
  int get score =>
      (donatedItems * 10) + (completedDeliveries * 20) + (ongsSupported * 5);

  String get level {
    if (score >= 500) return 'Guardião';
    if (score >= 200) return 'Embaixador';
    if (score >= 50) return 'Colaborador';
    return 'Iniciante';
  }

  String get levelEmoji {
    if (score >= 500) return '🛡️';
    if (score >= 200) return '🌟';
    if (score >= 50) return '🤝';
    return '🌱';
  }

  double get nextLevelProgress {
    if (score >= 500) return 1.0;
    if (score >= 200) return (score - 200) / 300.0;
    if (score >= 50) return (score - 50) / 150.0;
    return score / 50.0;
  }

  int get nextLevelScore {
    if (score >= 500) return 500;
    if (score >= 200) return 500;
    if (score >= 50) return 200;
    return 50;
  }
}
