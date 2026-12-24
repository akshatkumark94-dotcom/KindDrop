import 'package:flutter_test/flutter_test.dart';
import 'package:food_app/models/food_analysis.dart';

void main() {
  test('reads a complete reply', () {
    final result = FoodAnalysis.fromJson({
      'foodType': ' Vegetable pulao ',
      'quantity': '2 trays',
      'freshness': 'Looks fresh',
      'conditionScore': 0.8,
      'summary': 'Two trays of rice with vegetables.',
    });

    expect(result.foodType, 'Vegetable pulao');
    expect(result.quantity, '2 trays');
    expect(result.freshness, 'Looks fresh');
    expect(result.conditionScore, 0.8);
    expect(result.summary, 'Two trays of rice with vegetables.');
  });

  test('accepts whole numbers and numeric text as scores', () {
    expect(FoodAnalysis.fromJson({'conditionScore': 1}).conditionScore, 1.0);
    expect(FoodAnalysis.fromJson({'conditionScore': '0.5'}).conditionScore, 0.5);
  });

  test('drops scores outside the 0 to 1 range', () {
    expect(FoodAnalysis.fromJson({'conditionScore': 9.5}).conditionScore, isNull);
    expect(FoodAnalysis.fromJson({'conditionScore': -1}).conditionScore, isNull);
    expect(FoodAnalysis.fromJson({'conditionScore': 'good'}).conditionScore, isNull);
  });

  test('uses empty text when fields are missing', () {
    final result = FoodAnalysis.fromJson({});

    expect(result.foodType, isEmpty);
    expect(result.quantity, isEmpty);
    expect(result.conditionScore, isNull);
  });
}
