import 'package:cobrago_restaurant/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches', (tester) async {
    await tester.pumpWidget(const CobragoRestaurantApp());
    await tester.pumpAndSettle();

    expect(find.text('COBRAGO Restaurant'), findsOneWidget);
  });
}
