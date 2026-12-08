import 'package:flutter_test/flutter_test.dart';
import 'package:clientes_omv/main.dart';

void main() {
  testWidgets('App should build without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const ClientesOmvApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Clientes OMV'), findsOneWidget);
  });
}
