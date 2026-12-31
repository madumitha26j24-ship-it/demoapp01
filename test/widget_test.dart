import 'package:flutter_test/flutter_test.dart';
import 'package:tripfee/app.dart';

void main() {
  testWidgets('Splash screen displays Tripfee and navigates to home', (
    tester,
  ) async {
    await tester.pumpWidget(const TripfeeApp());

    expect(find.text('Tripfee'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Total Trip Fees'), findsOneWidget);
  });
}
