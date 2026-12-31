import 'package:flutter_test/flutter_test.dart';
import 'package:tripfee/app.dart';

void main() {
  testWidgets('Splash screen navigates to login screen', (tester) async {
    await tester.pumpWidget(const TripfeeApp());

    expect(find.text('Tripfee'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
