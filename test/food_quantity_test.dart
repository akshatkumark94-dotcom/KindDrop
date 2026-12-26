import 'package:flutter_test/flutter_test.dart';
import 'package:food_app/models/food_quantity.dart';

void main() {
  test('reads the amount and unit', () {
    expect(FoodQuantity.parse('6 kg').toString(), '6 kg');
    expect(FoodQuantity.parse('~5kg').toString(), '5 kg');
    expect(FoodQuantity.parse('2.5 KG').toString(), '2.5 kg');
    expect(FoodQuantity.parse('3 trays (large)').toString(), '3 trays');
  });

  test('falls back to units when no unit is given', () {
    expect(FoodQuantity.parse('20').toString(), '20 units');
    expect(FoodQuantity.parse('some').toString(), '0 units');
  });
}
