import 'package:flutter_test/flutter_test.dart';
import 'package:tripfee/app.dart';

void main() {
  testWidgets('Tripfee home screen renders title and total', (tester) async {
    await tester.pumpWidget(const TripfeeApp());

    expect(find.text('Tripfee'), findsOneWidget);
    expect(find.text('Total Trip Fees'), findsOneWidget);
  });
}
