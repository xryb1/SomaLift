import 'package:flutter_test/flutter_test.dart';
import 'package:somalift/app/soma_lift_app.dart';

void main() {
  testWidgets('Home screen shows welcome text', (WidgetTester tester) async {
    await tester.pumpWidget(const SomaLiftApp());

    expect(find.text('Welcome to SomaLift'), findsOneWidget);
  });
}
