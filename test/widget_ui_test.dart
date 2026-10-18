import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pechat_pay/presentation/presentation/componets/rating_components/all_time_unpaid_pechats.dart';

void main() {
  testWidgets('AllTimeUnpaidPechats renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AllTimeUnpaidPechats(),
        ),
      ),
    );

    expect(find.byType(AllTimeUnpaidPechats), findsOneWidget);
  });
}
