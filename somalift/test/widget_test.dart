import 'package:flutter_test/flutter_test.dart';
import 'package:somalift/app/soma_lift_app.dart';

void main() {
  testWidgets('Home screen shows navigation tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const SomaLiftApp());

    expect(find.text('SomaLift'), findsOneWidget);
    expect(find.text('Exercises'), findsOneWidget);
    expect(find.text('Recovery'), findsOneWidget);
  });
}
