import 'package:flutter_test/flutter_test.dart';
import 'package:app_lab_challenges/models/product_model.dart';

void main() {
  test('Parses numeric price', () {
    final p = ProductModel.fromJson({'id': 1, 'title': 'Test', 'price': 10});
    expect(p.price, 10.0);
  });
}
