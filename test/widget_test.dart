import 'package:cobrago_restaurant/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app builds with neutral Material 3 theme', (tester) async {
    await tester.pumpWidget(const CobragoRestaurantApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
    expect(find.text('COBRAGO Restaurant'), findsOneWidget);
  });
}
