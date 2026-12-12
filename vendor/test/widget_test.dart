import 'package:flutter_test/flutter_test.dart';
import 'package:passwala_vendor/main.dart';

void main() {
  testWidgets('Passwala Vendor smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PasswalaVendorApp());
    expect(find.byType(PasswalaVendorApp), findsOneWidget);
  });
}
