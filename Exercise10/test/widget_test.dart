import 'package:flutter_test/flutter_test.dart';

import 'package:currency_converter/main.dart';

void main() {
  testWidgets('currency input screen renders expected controls', (WidgetTester tester) async {
    await tester.pumpWidget(const CurrencyConverterApp());

    expect(find.text('Currency Input'), findsOneWidget);
    expect(find.text('Go to Summary'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);
    expect(find.text('CAD'), findsOneWidget);
  });
}
