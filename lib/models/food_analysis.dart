/// What Gemini suggests about a food photo.
///
/// These are suggestions for the donor to check. A photo cannot prove that
/// food is safe to eat.
class FoodAnalysis {
  const FoodAnalysis({
    required this.foodType,
    required this.quantity,
    required this.freshness,
    required this.conditionScore,
    required this.summary,
  });

  final String foodType;
  final String quantity;
  final String freshness;

  /// Visible condition from 0.0 (poor) to 1.0 (good), or null if unknown.
  final double? conditionScore;
  final String summary;

  factory FoodAnalysis.fromJson(Map<String, dynamic> json) {
    return FoodAnalysis(
      foodType: _text(json['foodType']),
      quantity: _text(json['quantity']),
      freshness: _text(json['freshness']),
      conditionScore: _score(json['conditionScore']),
      summary: _text(json['summary']),
    );
  }

  static String _text(Object? value) => value?.toString().trim() ?? '';

  /// Scores outside the agreed range are dropped rather than guessed at.
  static double? _score(Object? value) {
    final score = double.tryParse(value?.toString() ?? '');
    if (score == null || score.isNaN || score < 0 || score > 1) return null;
    return score;
  }
}
