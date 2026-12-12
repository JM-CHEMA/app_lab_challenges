import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lab_challenges/models/product_model.dart';
import 'package:app_lab_challenges/widgets/product_card.dart';

void main() {
  testWidgets('Displays title and handles tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductCard(
            product: const ProductModel(
              id: 1,
              title: 'Demo',
              description: '',
              thumbnail: '',
              category: '',
              price: 12,
            ),
            onTap: () => tapped = true,
          ),
        ),
      ),
    );
    expect(find.text('Demo'), findsOneWidget);
    await tester.tap(find.text('Demo'));
    expect(tapped, true);
  });
}
