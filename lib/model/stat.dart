class Stat {

  final String week;
  final String successRate;
  final String ratio;

  const Stat({
    required this.week,
    required this.successRate,
    required this.ratio
  });

  Map<String, dynamic> toMap() {
    return {
      'week': week,
      'success_rate': successRate,
      'ratio': ratio
    };
  }

}