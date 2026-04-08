import 'package:flutter_test/flutter_test.dart';
import 'package:smart_invisible_shield/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartShieldApp());
    expect(find.text('Good afternoon, Anika'), findsOneWidget);
  });
}
